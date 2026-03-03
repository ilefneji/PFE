import { Injectable } from '@nestjs/common';
import { PrismaService } from '../prisma/prisma.service';
import { MailService } from '../mail/mail.service';
import { SubscriptionCodeUtils } from './subscription-code.utils';

@Injectable()
export class SubscriptionCodesService {
  constructor(
    private readonly prisma: PrismaService,
    private readonly mailService: MailService,
    private readonly subscriptionCodeUtils: SubscriptionCodeUtils,
  ) {}

  /**
   * Create a subscription code for a project
   * @param projectId The ID of the project
   * @param numberOfMembers The number of members allowed by this code
   * @param maxUses Optional maximum number of times this code can be used
   * @returns The created subscription code
   */
  async createSubscriptionCode(projectId: number, numberOfMembers: number, maxUses?: number) {
    // Check if the project exists
    const project = await this.prisma.prismaClient.project.findUnique({
      where: { id: projectId },
    });
    
    if (!project) {
      throw new Error('Project not found');
    }
    
    // Create the subscription code
    const subscriptionCode = await this.subscriptionCodeUtils.createSubscriptionCode(projectId, numberOfMembers, maxUses);
    
    // Get project owner to send email notification
    const projectOwner = await this.prisma.prismaClient.userProject.findFirst({
      where: {
        projectId,
        role: 'owner',
      },
      include: {
        user: true,
      },
    });
    
    if (projectOwner && projectOwner.user) {
      // Send email notification to project owner
      await this.mailService.sendSubscriptionCode(
        projectOwner.user.email,
        project.name,
        subscriptionCode.code,
        numberOfMembers
      );
    }
    
    return subscriptionCode;
  }

  /**
   * Verify a subscription code
   * @param code The code to verify
   * @returns The subscription code details if valid
   */
  async verifySubscriptionCode(code: string) {
    const subscriptionCode = await this.subscriptionCodeUtils.verifyCode(code);
    
    if (!subscriptionCode) {
      throw new Error('Invalid subscription code');
    }
    
    return subscriptionCode;
  }

  /**
   * Validate a subscription code and check if it can be used
   * @param code The code to validate
   * @returns Validation result with details
   */
  async validateSubscriptionCode(code: string) {
    return await this.subscriptionCodeUtils.validateCode(code);
  }

  /**
   * Use a subscription code and track its usage
   * @param code The code to use
   * @param userEmail Optional email of the user who used the code
   * @returns The updated subscription code
   */
  async useSubscriptionCode(code: string, userEmail?: string) {
    // First validate the code
    const validation = await this.validateSubscriptionCode(code);
    
    if (!validation.isValid) {
      throw new Error(validation.message);
    }
    
    // Track the code usage
    const updatedCode = await this.subscriptionCodeUtils.trackCodeUsage(code);
    
    // Get the project details
    const project = await this.prisma.prismaClient.project.findUnique({
      where: { id: updatedCode.projectId },
      include: {
        userProjects: {
          where: { role: 'owner' },
          include: { user: true },
        },
      },
    });
    
    // Notify project owner about code usage
    const projectOwner = project?.userProjects.find(up => up.role === 'owner');
    if (projectOwner && projectOwner.user && project) {
      // Send email notification about code usage
      await this.mailService.sendSubscriptionCodeUsageNotification(
        projectOwner.user.email,
        project.name,
        code,
        userEmail || 'Un utilisateur',
        updatedCode.remainingUses
      );
    }
    
    return updatedCode;
  }

  /**
   * Get all subscription codes for a project
   * @param projectId The ID of the project
   * @returns Array of subscription codes
   */
  async getSubscriptionCodesByProject(projectId: number) {
    return this.prisma.prismaClient.subscriptionCode.findMany({
      where: { projectId },
      orderBy: { createdAt: 'desc' },
    });
  }

  /**
   * Use a subscription code with payment processing and add user to project
   * @param code The subscription code to use
   * @param userId The user ID for payment processing
   * @param paymentMethod Optional payment method
   * @param paymentRef Optional payment reference
   * @param notes Optional notes for payment
   * @returns The updated subscription code with payment result
   */
  async useSubscriptionCodeWithPayment(
    code: string,
    userId: number,
    paymentMethod?: string,
    paymentRef?: string,
    notes?: string,
  ) {
    // First validate the code
    const validation = await this.validateSubscriptionCode(code);
    if (!validation.isValid) throw new Error(validation.message);
    
    // Process payment and track usage
    const result = await this.subscriptionCodeUtils.trackCodeUsage(
      code,
      userId,
      paymentMethod,
      paymentRef,
      notes
    );

    // If payment was processed successfully, send notification
    if (result.paymentResult?.success) {
      // Get user and project information
      const [user, project] = await Promise.all([
        this.prisma.prismaClient.user.findUnique({
          where: { id: userId },
        }),
        this.prisma.prismaClient.project.findUnique({
          where: { id: result.projectId },
          include: {
            userProjects: {
              where: { role: 'owner' },
              include: { user: true },
            },
          },
        }),
      ]);

      // Get project owner
      const projectOwner = project?.userProjects.find(up => up.role === 'owner');
      
      // Send notification to project owner if both user and project owner exist
      if (user?.email && projectOwner?.user?.email && project) {
        await this.mailService.sendSubscriptionCodeUsageNotification(
          projectOwner.user.email,
          project.name,
          code,
          user.email,
          result.remainingUses
        );
      }
    }

    return result;
  }
}
