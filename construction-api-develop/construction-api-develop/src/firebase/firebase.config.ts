import * as admin from 'firebase-admin';
import { ServiceAccount } from 'firebase-admin';
import { Logger } from '@nestjs/common';
import * as path from 'path';
import * as fs from 'fs';

const logger = new Logger('FirebaseConfig');

// Firebase client configuration (for development/testing)
export const firebaseConfig = {
  apiKey: "AIzaSyDgX8-ILulZ1HAY8UTeivVv_HDXuJyi2uM",
  authDomain: "project-pi-63837.firebaseapp.com",
  projectId: "project-pi-63837",
  storageBucket: "project-pi-63837.firebasestorage.app",
  messagingSenderId: "420672794830",
  appId: "1:420672794830:web:2013ddfa4a3fdc54aca09f",
  measurementId: "G-XVG25YCF0N"
};

/**
 * Initialize Firebase Admin SDK
 * Supports multiple initialization methods:
 * 1. Using local service account key file
 * 2. Using a service account JSON file path (GOOGLE_APPLICATION_CREDENTIALS env var)
 * 3. Using environment variables for service account details
 * 4. Falling back to application default credentials
 * 5. Using just the project ID for limited functionality
 */
export function initializeFirebaseApp() {
  try {
    // Check if Firebase is already initialized
    if (admin.apps.length > 0) {
      return admin;
    }
    
    logger.log('Initializing Firebase Admin SDK...');
    
    // Option 1: Try to use the local service account key file
    const localServiceAccountPath = path.join(__dirname, 'serviceAccountKey.json');
    if (fs.existsSync(localServiceAccountPath)) {
      try {
        logger.log(`Using local service account file: ${localServiceAccountPath}`);
        // Read the file to check if it's been properly configured
        const serviceAccountContent = fs.readFileSync(localServiceAccountPath, 'utf8');
        const serviceAccount = JSON.parse(serviceAccountContent);
        
        // Check if the service account file has been configured
        if (serviceAccount.private_key.includes('Your private key content goes here')) {
          logger.warn('Local service account file exists but has not been configured');
          logger.warn('Please replace the placeholder values in serviceAccountKey.json with real values');
        } else {
          admin.initializeApp({
            credential: admin.credential.cert(localServiceAccountPath)
          });
          logger.log('Firebase Admin SDK initialized with local service account file');
          return admin;
        }
      } catch (localFileError) {
        logger.error(`Error using local service account file: ${localFileError.message}`);
        // Continue to next option
      }
    }
    
    // Option 2: Use service account JSON file if specified in env vars
    const serviceAccountPath = process.env.GOOGLE_APPLICATION_CREDENTIALS;
    if (serviceAccountPath) {
      logger.log(`Using service account file from env var: ${serviceAccountPath}`);
      try {
        admin.initializeApp({
          credential: admin.credential.cert(serviceAccountPath)
        });
        logger.log('Firebase Admin SDK initialized with service account file from env var');
        return admin;
      } catch (envFileError) {
        logger.error(`Error using service account file from env var: ${envFileError.message}`);
        // Continue to next option
      }
    }
    
    // Option 3: Use environment variables for service account details
    const projectId = process.env.FIREBASE_PROJECT_ID || firebaseConfig.projectId;
    const clientEmail = process.env.FIREBASE_CLIENT_EMAIL;
    let privateKey = process.env.FIREBASE_PRIVATE_KEY;
    
    // Handle private key formatting issues
    if (privateKey) {
      // Replace escaped newlines with actual newlines
      privateKey = privateKey.replace(/\\n/g, '\n');
      
      // Remove surrounding quotes if present
      if (privateKey.startsWith('"') && privateKey.endsWith('"')) {
        privateKey = privateKey.slice(1, -1);
      }
    }
    
    if (projectId && clientEmail && privateKey) {
      logger.log('Using service account details from environment variables');
      try {
        const serviceAccount: ServiceAccount = {
          projectId,
          clientEmail,
          privateKey
        };
        
        admin.initializeApp({
          credential: admin.credential.cert(serviceAccount)
        });
        logger.log('Firebase Admin SDK initialized with service account from env vars');
        return admin;
      } catch (envVarError) {
        logger.error(`Error initializing with env vars: ${envVarError.message}`);
        // Continue to next option
      }
    }
    
    // Option 4: Try application default credentials
    try {
      logger.log('Attempting to use application default credentials');
      admin.initializeApp({
        credential: admin.credential.applicationDefault(),
        projectId: projectId
      });
      logger.log('Firebase Admin SDK initialized with application default credentials');
      return admin;
    } catch (adcError) {
      logger.error(`Application default credentials failed: ${adcError.message}`);
      // Continue to fallback
    }
    
    // Option 5: Fallback to just using project ID (limited functionality)
    logger.warn('Falling back to limited initialization with just project ID');
    admin.initializeApp({
      projectId: projectId
    });
    logger.warn('Firebase Admin SDK initialized in limited mode (FCM may not work properly)');
    logger.warn('To enable full functionality, please configure a service account');
    return admin;
    
  } catch (error) {
    logger.error(`Error initializing Firebase Admin SDK: ${error.message}`);
    
    // Provide more detailed debugging information for common errors
    if (error.message.includes('Failed to parse private key') || error.message.includes('Invalid PEM')) {
      logger.error('Private key format issue detected. Please check that your FIREBASE_PRIVATE_KEY:');
      logger.error('1. Is properly formatted as a PEM key');
      logger.error('2. Has all newline characters (\\n) properly handled');
      logger.error('3. Is properly set in your environment variables without extra quotes');
      
      // Check if the key starts with the right format
      const privateKey = process.env.FIREBASE_PRIVATE_KEY || '';
      if (!privateKey.includes('-----BEGIN PRIVATE KEY-----')) {
        logger.error('Private key does not contain the expected PEM header');
      }
      
      // Check for common issues with environment variables
      if (privateKey.startsWith('"') || privateKey.endsWith('"')) {
        logger.error('Private key contains extra quotes that should be removed');
      }
    }
    
    // Last resort fallback
    try {
      if (admin.apps.length === 0) {
        admin.initializeApp({
          projectId: firebaseConfig.projectId
        });
        logger.warn('Initialized Firebase in emergency fallback mode');
      }
      return admin;
    } catch (fallbackError) {
      logger.error(`Fallback initialization also failed: ${fallbackError.message}`);
      return null;
    }
  }
}

export const getFirebaseAdmin = () => {
  return admin;
}
