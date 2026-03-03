import { Injectable } from '@nestjs/common';
import { PrismaService } from 'src/prisma/prisma.service';
import { WinstonLogger } from 'src/winston-logger.config';
import { FirebaseService } from 'src/firebase/firebase.service';

@Injectable()
export class NotificationService {
  logger = new WinstonLogger();

  constructor(
    private readonly prisma: PrismaService,
    private readonly firebaseService: FirebaseService
  ) {}

  async getNotificationCountByUserId(userId: number | string): Promise<{ count: number }> {
    const parsedUserId = typeof userId === 'string' ? parseInt(userId, 10) : userId;

   
    const count = await this.prisma.prismaClient.notification.count({
        where: { userId: parsedUserId, read: false },
    });

    return { count }; // Return in { count: number } format
}

  // 2. Add notifications for multiple users
  // Method overload signatures
  async addNotifications(userIds: number[], entity: string, entityId: number, message: string, status?: string, sendPush?: boolean, title?: string): Promise<{ count: number, pushSent?: number }>;
  async addNotifications(allUsers: boolean, entity: string, entityId: number, message: string, status?: string, sendPush?: boolean, title?: string): Promise<{ count: number, pushSent?: number }>;
  
  // Implementation
  async addNotifications(
    userIdsOrAllUsers: number[] | boolean,
    entity: string,
    entityId: number,
    message: string,
    status: string = 'pending', // Default status is 'pending'
    sendPush: boolean = false, // Whether to send push notification
    title: string = 'Notification' // Default title for push notification
  ): Promise<{ count: number, pushSent?: number }> {
    try {
      let userIds: number[] = [];
      console.log(`userIdsOrAllUsers: ${userIdsOrAllUsers}`);
      // If first parameter is true, get all user IDs
      if (typeof userIdsOrAllUsers === 'boolean' && userIdsOrAllUsers === true) {
        this.logger.info('Sending notification to all users');
        // Get all active users from the database
        const allUsers = await this.prisma.prismaClient.user.findMany({
          where: { isActive: true },
          select: { id: true, deviceToken: true } as any
        });
        userIds = allUsers.map(user => Number(user.id));
      } else if (Array.isArray(userIdsOrAllUsers)) {
        userIds = userIdsOrAllUsers;
      }
      
      // Create notifications for all the collected user IDs
      const batchPayload = await this.prisma.prismaClient.notification.createMany({
        data: userIds.map((userId) => ({
          userId,
          entity,
          entityId,
          message,
          status, // Include the status field
        })),
      });
      
 
        try {
          // Get device tokens for all users
          const users = await this.prisma.prismaClient.user.findMany({
            where: { 
              id: { in: userIds },
              deviceToken: { not: null } as any
            },
            select: { id: true, deviceToken: true } as any
          });
          
          // Filter out users without device tokens
          const validUsers = users.filter(user => (user as any).deviceToken);
          const tokens = validUsers.map(user => (user as any).deviceToken);
          
          if (tokens.length > 0) {
            this.logger.info(`Sending push notifications to ${tokens.length} users`);
            
            // Prepare data with entity information for deep linking
            const data = {
              entity,
              entityId: entityId.toString(),
              type: 'notification'
            };
            
            // Initialize pushSent counter
            
            // Send notifications to each token individually
            for (const token of tokens) { 
              try {
                await this.firebaseService.sendFcmHttpNotification(token, title, message, data);
                
                
               
              } catch (error) {
                this.logger.error(`Error sending notification to token ${token}: ${error.message}`);
                // Continue with the next token even if one fails
              }
            }
            
            this.logger.info(`Successfully sent  push notifications out of ${tokens.length} attempts`);
          } else {
            this.logger.warn('No valid device tokens found for the specified users');
          }
        } catch (error) {
          this.logger.error(`Error sending push notifications: ${error.message}`);
          // Continue execution even if push notifications fail
        }
      
      
      return { count: batchPayload.count,  };
    } catch (error) {
      console.error('Error creating notifications:', error);
      this.logger.error(`Error creating notifications: ${error.message}`);
      throw error; // Rethrow or handle the error as needed
    }
  }

  // 3. Get all notifications by user ID
  async getAllNotificationsByUserId(userId: number | string, take: number = 10, skip: number = 0) {
    const userIdInt = typeof userId === 'string' ? parseInt(userId, 10) : userId;

    // By default, Prisma will return all fields including the new status field
    return await this.prisma.prismaClient.notification.findMany({
      where: { userId: userIdInt },
      orderBy: { createdAt: 'desc' },
      take, // Limit the number of notifications
      skip, // Skip for pagination
    });
  }

  // 4. Mark notifications as read by their IDs and user ID
  async markNotificationsAsRead(userId: number): Promise<void> {
    try {
      if (!userId) {
        throw new Error('User ID is required');
      }
      
      const userIdInt = typeof userId === 'string' ? parseInt(userId, 10) : userId;
      
      await this.prisma.prismaClient.notification.updateMany({
        where: { 
          userId: userIdInt,
          read: false
        },
        data: { read: true },
      });
      
      console.log(`Marked all notifications as read for user ${userIdInt}`);
    } catch (error) {
      console.error(`Error marking notifications as read: ${error.message}`, error.stack);
      throw error;
    }
  }

  // 5. Mark all notifications as read for a specific user ID
  async markAllNotificationsAsReadByUserId(userId: number): Promise<void> {
    await this.prisma.prismaClient.notification.updateMany({
      where: { 
        userId: userId,
        read: false
      },
      data: { read: true },
    });
  }

  // 6. Update notification status to accepted
  async updateNotificationStatus(
    userId: number,
    entity: string,
    entityId: number,
    status: 'accepted' | 'rejected' | 'pending'
  ): Promise<void> {
    try {
      // Use type assertion to bypass TypeScript's type checking
      await this.prisma.prismaClient.notification.updateMany({
        where: {
          userId,
          entity,
          entityId,
        },
        data: {
          // Using type assertion to tell TypeScript that this is valid
          // even though it doesn't recognize the field in its type definitions
          status: status as any,
        },
      });
    } catch (error) {
      console.error(`Error updating notification status to ${status}:`, error);
      this.logger.error(`Error updating notification status to ${status}: ${error.message}`);
      throw error;
    }
  }

  // 7. Find notification by entity and entityId
  async findNotificationByEntityAndEntityId(
    userId: number,
    entity: string,
    entityId: number
  ) {
    return await this.prisma.prismaClient.notification.findFirst({
      where: {
        userId,
        entity,
        entityId,
      },
    });
  }
}
