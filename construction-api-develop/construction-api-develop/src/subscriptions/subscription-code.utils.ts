import { Injectable } from '@nestjs/common';
import { PrismaService } from '../prisma/prisma.service';
import * as crypto from 'crypto';
import { Prisma } from '@prisma/client';

@Injectable()
export class SubscriptionCodeUtils {
  constructor(private readonly prisma: PrismaService) {}

  /**
   * Generates a strong, unique 15-character subscription code
   * @returns Promise<string> A unique subscription code
   */
  async generateUniqueCode(): Promise<string> {
    let isUnique = false;
    let code: string;

    // Keep generating codes until we find a unique one
    while (!isUnique) {
      // Generate a strong random code of 15 characters
      code = this.generateStrongCode(15);
      
      // Check if the code already exists in the database using raw query
      const result = await this.prisma.prismaClient.$queryRaw`
        SELECT * FROM "SubscriptionCode" WHERE code = ${code} LIMIT 1
      `;

      // If no existing code is found, we have a unique code
      if (!result || (Array.isArray(result) && result.length === 0)) {
        isUnique = true;
      }
    }

    return code;
  }

  /**
   * Generates a strong random code of specified length
   * @param length The length of the code to generate
   * @returns string A random code
   */
  private generateStrongCode(length: number): string {
    // Define characters to use in the code (alphanumeric excluding ambiguous characters)
    const chars = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
    
    // Generate random bytes
    const randomBytes = crypto.randomBytes(length);
    
    // Convert random bytes to characters from our set
    let result = '';
    for (let i = 0; i < length; i++) {
      // Use modulo to map the byte to our character set
      const randomIndex = randomBytes[i] % chars.length;
      result += chars[randomIndex];
    }
    
    return result;
  }

  /**
   * Creates a new subscription code for a project
   * @param projectId The ID of the project
   * @param numberOfMembers The number of members allowed by this code
   * @param maxUses Optional maximum number of times this code can be used
   * @returns Promise<object> The created subscription code
   */
  async createSubscriptionCode(projectId: number, numberOfMembers: number, maxUses?: number) {
    // Generate a unique code
    const code = await this.generateUniqueCode();
    
    // Create the subscription code in the database using raw query
    await this.prisma.prismaClient.$executeRaw`
      INSERT INTO "SubscriptionCode" ("code", "numberOfMembers", "projectId", "remainingUses", "isUsed", "usedCount", "createdAt", "updatedAt")
      VALUES (${code}, ${numberOfMembers}, ${projectId}, ${maxUses}, false, 0, NOW(), NOW())
    `;
    
    // Fetch the created subscription code
    const results = await this.prisma.prismaClient.$queryRaw`
      SELECT * FROM "SubscriptionCode" WHERE code = ${code}
    `;
    
    // Extract the first result from the array
    const subscriptionCode = Array.isArray(results) && results.length > 0 ? results[0] : null;
    
    return subscriptionCode;
  }

  /**
   * Verifies if a subscription code is valid
   * @param code The code to verify
   * @returns Promise<object|null> The subscription code if valid, null otherwise
   */
  async verifyCode(code: string) {
    const results = await this.prisma.prismaClient.$queryRaw`
      SELECT sc.*, p.* 
      FROM "SubscriptionCode" sc
      LEFT JOIN "Project" p ON sc."projectId" = p.id
      WHERE sc.code = ${code}
    `;
    
    // Return null if no results found
    if (!results || (Array.isArray(results) && results.length === 0)) {
      return null;
    }
    
    // Format the result to match the expected structure
    const result = Array.isArray(results) ? results[0] : results;
    return {
      ...result,
      project: {
        id: result.id,
        name: result.name,
        // Include other project fields as needed
      }
    };
  }

  /**
   * Checks if a subscription code is valid and can be used
   * @param code The code to validate
   * @returns Object with validation result and message
   */
  async validateCode(code: string) {
    const subscriptionCode = await this.verifyCode(code);
    
    if (!subscriptionCode) {
      return { isValid: false, message: 'Invalid subscription code' };
    }
    
    // Check if the code has usage limits and if it's exceeded
    if (subscriptionCode.remainingUses !== null) {
      if (subscriptionCode.remainingUses <= 0) {
        return { isValid: false, message: 'This subscription code has reached its usage limit' };
      }
    }
    
    return { 
      isValid: true, 
      message: 'Valid subscription code', 
      subscriptionCode 
    };
  }

  /**
   * Tracks the usage of a subscription code and processes payment if userId is provided
   * @param code The code that was used
   * @param userId Optional user ID for payment processing
   * @param paymentMethod Optional payment method
   * @param paymentRef Optional payment reference
   * @param notes Optional notes for payment
   * @returns The updated subscription code with payment result
   */
  async trackCodeUsage(
    code: string,
    userId?: number,
    paymentMethod?: string,
    paymentRef?: string,
    notes?: string
  ) {
    // First verify the code exists
    const subscriptionCode = await this.verifyCode(code);
    
    if (!subscriptionCode) {
      throw new Error('Invalid subscription code');
    }
    
    // Calculate the remaining uses if applicable
    const remainingUses = subscriptionCode.remainingUses !== null 
      ? Math.max(0, subscriptionCode.remainingUses - 1) 
      : null;
    
    // Get current timestamp
    const now = new Date();
    
    // Update the subscription code with usage information using raw query
    await this.prisma.prismaClient.$executeRaw`
      UPDATE "SubscriptionCode"
      SET "isUsed" = true,
          "usedAt" = COALESCE("usedAt", ${now}),
          "usedCount" = "usedCount" + 1,
          "remainingUses" = ${remainingUses},
          "updatedAt" = ${now}
      WHERE "code" = ${code}
    `;
    
    // Initialize payment result
    let paymentResult = null;
    
    // Process payment if userId is provided
    if (userId) {
      // Find active subscription for the project
      const activeSubscription = await this.prisma.prismaClient.subscription.findFirst({
        where: {
          projectId: subscriptionCode.projectId,
          status: 'active',
        },
        orderBy: [
          { id: 'desc' }
        ],
      });
      
      if (activeSubscription) {
        // Update subscription user payment status
        const existingSubscriptionUser = await this.prisma.prismaClient.subscriptionUser.findFirst({
          where: {
            subscriptionId: activeSubscription.id,
            userId: userId,
          },
        });
        
        const subscriptionUser = existingSubscriptionUser
          ? await this.prisma.prismaClient.subscriptionUser.update({
              where: { id: existingSubscriptionUser.id },
              data: { isPaid: true }
            })
          : await this.prisma.prismaClient.subscriptionUser.create({
              data: {
                subscriptionId: activeSubscription.id,
                userId: userId,
                isPaid: true
              }
            });
        
        // Create payment history record
        const paymentHistory = await this.prisma.prismaClient.paymentHistory.create({
          data: {
            subscriptionId: activeSubscription.id,
            amount: activeSubscription.price || 0,
            paymentMethod: paymentMethod || 'subscription_code',
            paymentRef: paymentRef || code,
            notes: notes || `Payment via subscription code: ${code}`
          }
        });
        
        // Increment stakeholder count in project
        await this.prisma.prismaClient.project.update({
          where: { id: subscriptionCode.projectId },
          data: {
            stakeholderPaid: {
              increment: 1
            }
          }
        });
        
        // Check if user is already in the project
        const existingUserProject = await this.prisma.prismaClient.userProject.findFirst({
          where: {
            projectId: subscriptionCode.projectId,
            userId: userId
          }
        });
        
        // Add user to project if not already a member
        if (!existingUserProject) {
          await this.prisma.prismaClient.userProject.create({
            data: {
              projectId: subscriptionCode.projectId,
              userId: userId,
              role: 'member',
              status: 'active'
            }
          });
        }
        
        paymentResult = {
          success: true,
          subscription: activeSubscription,
          payment: paymentHistory,
          userAddedToProject: !existingUserProject
        };
      }
    }
    
    // Get the updated subscription code
    const updatedCode = await this.verifyCode(code);
    
    // Return the updated subscription code with payment result
    return {
      ...updatedCode,
      paymentResult
    };
  }
}
