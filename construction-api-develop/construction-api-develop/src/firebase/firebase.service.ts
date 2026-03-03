import { Injectable, OnModuleInit } from '@nestjs/common';
import axios from 'axios';
import * as admin from 'firebase-admin';
import * as path from 'path';
import { WinstonLogger } from '../winston-logger.config';
import * as fs from 'fs';

@Injectable()
export class FirebaseService implements OnModuleInit {
  private admin: any;
  private logger = new WinstonLogger();

  onModuleInit() {
    try {
      // Explicitly use the local service account key file
      const serviceAccountPath =  JSON.parse(fs.readFileSync('./assets/serviceAccountKey.json', 'utf-8'));
      
      // Initialize Firebase Admin SDK with the service account key file
      if (admin.apps.length === 0) {
        this.admin = admin.initializeApp({
          credential: admin.credential.cert(serviceAccountPath)
        });
      } else {
        this.admin = admin.app();
      }
      
      this.logger.info('Firebase Admin SDK initialized successfully with local service account file');
    } catch (error) {
      this.logger.error(`Failed to initialize Firebase Admin SDK: ${error.message}`);
    }
  }

  
 // Helper method to validate FCM configuration
 async validateFcmConfig(): Promise<{ isValid: boolean; errors: string[] }> {
  const errors: string[] = [];
  
  // Check environment variables
  if (!process.env.FIREBASE_PROJECT_ID) {
    errors.push('FIREBASE_PROJECT_ID environment variable is missing');
  } else if (!process.env.FIREBASE_PROJECT_ID.match(/^[a-z0-9-]+$/)) {
    errors.push(`Invalid FIREBASE_PROJECT_ID format: ${process.env.FIREBASE_PROJECT_ID}`);
  }
  
  if (!process.env.FIREBASE_SERVER_KEY) {
    errors.push('FIREBASE_SERVER_KEY environment variable is missing');
  }
  
  // Check Admin SDK
  if (!this.admin) {
    errors.push('Firebase Admin SDK is not initialized');
  } else if (!this.admin.messaging) {
    errors.push('Firebase Admin messaging service is not available');
  }
  
  // Test access token generation
  try {
    const token = await this.getAccessToken();
    if (!token) {
      errors.push('Unable to generate access token for FCM v1 API');
    }
  } catch (error: any) {
    errors.push(`Access token generation failed: ${error.message}`);
  }
  
  return {
    isValid: errors.length === 0,
    errors
  };
}

async sendFcmHttpNotification(
token: string,
title: string,
body: string,
data: Record<string, string> = {},
sound: string = 'default',
imageUrl?: string,
deepLink?: string,
) {
try {
  if (!token) {
    throw new Error('Device token is required');
  }
  
  // Try to use Firebase Admin SDK first
  if (this.admin && this.admin.messaging) {
    try {
      // Prepare the message for Admin SDK
      const message: any = {
        token,
        notification: {
          title,
          body,
          ...(imageUrl && { imageUrl }),
        },
        data: {
          ...data,
          // Convert all data values to strings as required by FCM
          ...(Object.keys(data).reduce((acc, key) => {
            acc[key] = String(data[key]);
            return acc;
          }, {} as Record<string, string>)),
          ...(deepLink && { click_action: deepLink }),
        },
        android: {
          notification: {
            sound,
            ...(imageUrl && { imageUrl }),
          },
          priority: 'high' as const,
        },
        apns: {
          payload: {
            aps: {
              sound,
              'content-available': 1,
              ...(imageUrl && { 'mutable-content': 1 }),
            },
          },
          fcmOptions: {
            ...(imageUrl && { imageUrl }),
          },
        },
      };
      
      this.logger.info(`Sending FCM notification via Admin SDK to token: ${token.substring(0, 20)}...`);
      await this.admin.messaging().send(message);
      this.logger.info(`Successfully sent FCM notification via Admin SDK`);
      return { success: true};
    } catch (adminError: any) {
      this.logger.warn(`Failed to send via Admin SDK: ${adminError.message}, falling back to HTTP API`);
      // Fall through to HTTP API if Admin SDK fails
    }
  }
  
  // Get access token for v1 API
  const accessToken = await this.getAccessToken();
  const projectId = process.env.FIREBASE_PROJECT_ID;
  
  if (accessToken && projectId) {
    try {
      // Validate project ID format
      if (!projectId.match(/^[a-z0-9-]+$/)) {
        throw new Error(`Invalid project ID format: ${projectId}`);
      }
      
      const v1Endpoint = `https://fcm.googleapis.com/v1/projects/${projectId}/messages:send`;
      this.logger.debug(`Using FCM v1 endpoint: ${v1Endpoint}`);
      const v1Payload = {
        message: {
          token,
          notification: {
            title,
            body,
            ...(imageUrl && { image: imageUrl }),
          },
          data: {
            ...data,
            // Ensure all data values are strings
            ...(Object.keys(data).reduce((acc, key) => {
              acc[key] = String(data[key]);
              return acc;
            }, {} as Record<string, string>)),
            ...(deepLink && { click_action: deepLink }),
          },
          android: {
            notification: {
              sound,
              ...(imageUrl && { image: imageUrl }),
            },
            priority: 'high' as const,
          },
          apns: {
            payload: {
              aps: {
                sound,
                'content-available': 1,
                ...(imageUrl && { 'mutable-content': 1 }),
              },
            },
            fcmOptions: {
              ...(imageUrl && { image: imageUrl }),
            },
          },
        },
      };
      
      this.logger.info(`Sending FCM v1 notification to token: ${token.substring(0, 20)}...`);
      
      const v1Response = await axios.post(v1Endpoint, v1Payload, {
        headers: {
          'Content-Type': 'application/json',
          'Authorization': `Bearer ${accessToken}`,
        },
        timeout: 10000, // 10 second timeout
      });
      
      this.logger.info(`Successfully sent FCM v1 notification`);
      return { success: true, data: v1Response.data };
      
    } catch (v1Error: any) {
      this.logger.error(`FCM v1 API Error Details:`);
      this.logger.error(`- Status: ${v1Error.response?.status}`);
      this.logger.error(`- Status Text: ${v1Error.response?.statusText}`);
      this.logger.error(`- Project ID: ${projectId}`);
      this.logger.error(`- Error Message: ${v1Error.message}`);
      
      if (v1Error.response?.status === 404) {
        this.logger.error(`404 Error: Check if project ID '${projectId}' is correct and FCM API is enabled`);
      }
      
      this.logger.warn(`Failed to send via FCM v1 API: ${v1Error.message}, falling back to legacy API`);
      // Fall through to legacy API
    }
  }
  
  // Fallback to legacy FCM API
  const serverKey = process.env.FIREBASE_SERVER_KEY;
  if (!serverKey) {
    throw new Error('Firebase server key is not configured in environment variables');
  }
  
  // Validate server key format (should be a long string)
  if (serverKey.length < 50) {
    this.logger.warn(`FIREBASE_SERVER_KEY appears to be too short (${serverKey.length} chars). Check if it's correct.`);
  }
  
  // Prepare the notification object for HTTP API
  const notification = {
    title,
    body,
    sound,
    ...(imageUrl && { image: imageUrl }),
  };
  
  // Prepare the data object with optional fields
  const notificationData = {
    ...data,
    title: String(title),
    body: String(body),
    ...(imageUrl && { image: imageUrl }),
    ...(deepLink && { click_action: deepLink }),
  };
  
  // Prepare the payload for FCM HTTP API
  // Note: For single device, use 'to'. For multiple devices, use 'registration_ids'
  const payload = {
    to: token,
    notification,
    data: notificationData,
    priority: 'high',
    content_available: true,
  };
  
  this.logger.info(`Sending FCM legacy notification to token: ${token.substring(0, 20)}...`);
  this.logger.debug(`FCM payload: ${JSON.stringify(payload, null, 2)}`);
  
  try {
    // Validate token format (FCM tokens are typically long strings)
    if (!token || token.length < 50) {
      this.logger.warn(`Device token appears invalid (length: ${token?.length || 0}). FCM may reject it.`);
    }
    
    // Try both FCM API endpoints - the legacy endpoint might have changed or be region-specific
    let response;
    try {
      this.logger.info('Attempting to send notification using primary FCM endpoint');
      response = await axios.post('https://fcm.googleapis.com/fcm/send', payload, {
        headers: {
          'Content-Type': 'application/json',
          'Authorization': `key=${serverKey}`,
        },
        timeout: 10000, // 10 second timeout
      });
    } catch (primaryEndpointError: any) {
      this.logger.warn(`Primary FCM endpoint failed: ${primaryEndpointError.message}, trying alternative endpoint`);
      
      // Try alternative endpoint
      response = await axios.post('https://android.googleapis.com/gcm/send', payload, {
        headers: {
          'Content-Type': 'application/json',
          'Authorization': `key=${serverKey}`,
        },
        timeout: 10000, // 10 second timeout
      });
    }
    
    this.logger.info(`Successfully sent FCM legacy notification`);
    this.logger.debug(`FCM response: ${JSON.stringify(response.data, null, 2)}`);
    
    return { success: true, data: response.data };
  } catch (legacyError: any) {
    this.logger.error(`FCM legacy API error: ${legacyError.message}`);
    if (legacyError.response) {
      this.logger.error(`FCM error status: ${legacyError.response.status}`);
      this.logger.error(`FCM error response: ${JSON.stringify(legacyError.response.data, null, 2)}`);
      
      if (legacyError.response.status === 404) {
        this.logger.error('404 Error: The FCM legacy API endpoint might have changed or your server key is invalid');
      } else if (legacyError.response.status === 401) {
        this.logger.error('401 Error: Your server key is invalid or expired');
      } else if (legacyError.response.status === 400) {
        this.logger.error('400 Error: The request payload is malformed - check token format');
      }
    }
    
    throw new Error(`Failed to send FCM legacy notification: ${legacyError.message}`);
  }
  
} catch (error: any) {
  this.logger.error(`Error sending FCM notification: ${error.message}`);
  if (error.response) {
    this.logger.error(`FCM error response: ${JSON.stringify(error.response.data, null, 2)}`);
    this.logger.error(`FCM error status: ${error.response.status}`);
  }
  throw new Error(`Failed to send FCM notification: ${error.message}`);
}
}
  /**
   * Get an access token for FCM v1 API
   * Attempts to get a valid Google OAuth2 access token using the Firebase Admin SDK
   */
  private async getAccessToken(): Promise<string | null> {
    try {
      if (!this.admin) {
        this.logger.warn('Firebase Admin SDK not initialized, cannot get access token');
        return null;
      }
      
      // Check if we have credential access
      if (this.admin.credential && typeof this.admin.credential.getAccessToken === 'function') {
        const tokenData = await this.admin.credential.getAccessToken();
        if (tokenData && tokenData.access_token) {
          this.logger.info('Successfully obtained access token from Firebase Admin SDK');
          return tokenData.access_token;
        }
      }
      
      // Try application default credentials
      if (this.admin.credential && this.admin.credential.applicationDefault) {
        try {
          const appDefaultCredential = this.admin.credential.applicationDefault();
          if (appDefaultCredential && typeof appDefaultCredential.getAccessToken === 'function') {
            const tokenResult = await appDefaultCredential.getAccessToken();
            if (tokenResult && tokenResult.token) {
              this.logger.info('Successfully obtained access token from application default credentials');
              return tokenResult.token;
            }
          }
        } catch (credError: any) {
          this.logger.warn(`Failed to get token from application default credentials: ${credError.message}`);
        }
      }
      
      this.logger.warn('Could not obtain access token, falling back to legacy FCM API');
      return null;
    } catch (error: any) {
      this.logger.error(`Error getting access token: ${error.message}`);
      return null;
    }
  }
}
