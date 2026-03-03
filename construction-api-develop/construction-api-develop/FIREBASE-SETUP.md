# Firebase Push Notification Setup

This document explains how to set up Firebase Cloud Messaging (FCM) for sending push notifications to users via their device tokens in the construction-api project.

## Prerequisites

1. A Firebase project created in the [Firebase Console](https://console.firebase.google.com/)
2. Firebase Admin SDK service account credentials

## Setup Instructions

### 1. Get Firebase Service Account Credentials

1. Go to your Firebase project in the [Firebase Console](https://console.firebase.google.com/)
2. Navigate to Project Settings > Service Accounts
3. Click "Generate new private key"
4. Save the JSON file securely

### 2. Configure Environment Variables

Add the following variables to your `.env` file:

```
# Firebase Configuration
FIREBASE_PROJECT_ID=your-firebase-project-id
FIREBASE_PRIVATE_KEY="-----BEGIN PRIVATE KEY-----\nYour Private Key Here\n-----END PRIVATE KEY-----\n"
FIREBASE_CLIENT_EMAIL=your-firebase-client-email@example.com
```

Make sure to replace the placeholder values with your actual Firebase service account credentials.

### 3. Using the Push Notification API

The API now supports sending push notifications to users through their device tokens. Here are the available endpoints:

#### Send to a specific user by userId

```
POST /notifications/send-to-user
```

Request body:
```json
{
  "userId": 123,
  "title": "Notification Title",
  "body": "Notification message content",
  "data": {
    "key1": "value1",
    "key2": "value2"
  },
  "entity": "task",
  "entityId": 456
}
```

#### Send to multiple users

```
POST /notifications/send-to-multiple-users
```

Request body:
```json
{
  "userIds": [123, 456, 789],
  "title": "Notification Title",
  "body": "Notification message content",
  "data": {
    "key1": "value1",
    "key2": "value2"
  },
  "entity": "project",
  "entityId": 789
}
```

## Client-Side Integration

To receive push notifications on client devices, you'll need to:

1. Initialize Firebase in your client app (iOS, Android, or Web)
2. Request and obtain the device token
3. Send the device token to the server using the `/users/update-device-token` endpoint
4. Set up notification handlers in your client app

## Troubleshooting

If notifications are not being delivered:

1. Verify that the device token is correctly stored in the user record
2. Check that the Firebase service account credentials are correct
3. Look for any errors in the server logs
4. Ensure the client app has proper permissions for receiving notifications
