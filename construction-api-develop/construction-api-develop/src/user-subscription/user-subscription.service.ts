import { Injectable, NotFoundException, Inject, forwardRef } from '@nestjs/common';
import { CreateUserSubscriptionDto } from './dto/create-user-subscription.dto';
import { UpdateUserSubscriptionDto } from './dto/update-user-subscription.dto';
import { PrismaService } from '../prisma/prisma.service';

@Injectable()
export class UserSubscriptionService {
  constructor(private prisma: PrismaService) {}

  async create(createUserSubscriptionDto: CreateUserSubscriptionDto) {
    try {
      const { userId, subscriptionId, isPaid } = createUserSubscriptionDto;
      
      // Check if user and subscription exist
      const user = await this.prisma.prismaClient.user.findUnique({ where: { id: userId } });
      const subscription = await this.prisma.prismaClient.subscription.findUnique({ where: { id: subscriptionId } });
      
      if (!user) {
        throw new NotFoundException(`User with ID ${userId} not found`);
      }
      
      if (!subscription) {
        throw new NotFoundException(`Subscription with ID ${subscriptionId} not found`);
      }
      
      // Create the subscription user
      const subscriptionUser = await this.prisma.prismaClient.subscriptionUser.create({
        data: {
          userId,
          subscriptionId,
          isPaid: isPaid || false
        }
      });
      
      return subscriptionUser;
    } catch (error) {
      if (error.code === 'P2002') {
        throw new Error('This user is already subscribed to this subscription');
      }
      throw new Error(error.message || 'Failed to create subscription user');
    }
  }
  
  async findAll(subscriptionId?: number, userId?: number) {
    const where: any = {};
    
    if (subscriptionId) {
      where.subscriptionId = subscriptionId;
    }
    
    if (userId) {
      where.userId = userId;
    }
    
    const subscriptionUsers = await this.prisma.prismaClient.subscriptionUser.findMany({
      where
    });
    
    // Fetch user and subscription details
    const detailedSubscriptionUsers = await Promise.all(
      subscriptionUsers.map(async (su) => {
        const user = await this.prisma.prismaClient.user.findUnique({
          where: { id: su.userId }
        });
        
        const subscription = await this.prisma.prismaClient.subscription.findUnique({
          where: { id: su.subscriptionId }
        });
        
        return { ...su, user, subscription };
      })
    );
    
    return detailedSubscriptionUsers;
  }
  
  async findOne(id: number) {
    const subscriptionUser = await this.prisma.prismaClient.subscriptionUser.findUnique({
      where: { id }
    });
    
    if (!subscriptionUser) {
      throw new NotFoundException(`SubscriptionUser with ID ${id} not found`);
    }
    
    // Fetch user and subscription details
    const user = await this.prisma.prismaClient.user.findUnique({
      where: { id: subscriptionUser.userId }
    });
    
    const subscription = await this.prisma.prismaClient.subscription.findUnique({
      where: { id: subscriptionUser.subscriptionId }
    });
    
    return { ...subscriptionUser, user, subscription };
  }
  
  async update(id: number, updateUserSubscriptionDto: UpdateUserSubscriptionDto) {
    const subscriptionUser = await this.prisma.prismaClient.subscriptionUser.findUnique({
      where: { id }
    });
    
    if (!subscriptionUser) {
      throw new NotFoundException(`SubscriptionUser with ID ${id} not found`);
    }
    
    const updated = await this.prisma.prismaClient.subscriptionUser.update({
      where: { id },
      data: updateUserSubscriptionDto
    });
    
    // Fetch user and subscription details
    const user = await this.prisma.prismaClient.user.findUnique({
      where: { id: updated.userId }
    });
    
    const subscription = await this.prisma.prismaClient.subscription.findUnique({
      where: { id: updated.subscriptionId }
    });
    
    return { ...updated, user, subscription };
  }
  
  async updatePaymentStatus(userId: number, subscriptionId: number, isPaid: boolean) {
    const subscriptionUser = await this.prisma.prismaClient.subscriptionUser.findFirst({
      where: {
        userId,
        subscriptionId
      }
    });
    
    if (!subscriptionUser) {
      throw new NotFoundException(`SubscriptionUser with userId ${userId} and subscriptionId ${subscriptionId} not found`);
    }
    
    const updated = await this.prisma.prismaClient.subscriptionUser.update({
      where: { id: subscriptionUser.id },
      data: { isPaid }
    });
    
    // Fetch user and subscription details
    const user = await this.prisma.prismaClient.user.findUnique({
      where: { id: updated.userId }
    });
    
    const subscription = await this.prisma.prismaClient.subscription.findUnique({
      where: { id: updated.subscriptionId }
    });
    
    return { ...updated, user, subscription };
  }
  
  async remove(id: number) {
    const subscriptionUser = await this.prisma.prismaClient.subscriptionUser.findUnique({
      where: { id }
    });
    
    if (!subscriptionUser) {
      throw new NotFoundException(`SubscriptionUser with ID ${id} not found`);
    }
    
    return this.prisma.prismaClient.subscriptionUser.delete({
      where: { id }
    });
  }
  
  async findByUserAndSubscription(userId: number, subscriptionId: number) {
    const subscriptionUser = await this.prisma.prismaClient.subscriptionUser.findFirst({
      where: {
        userId,
        subscriptionId
      }
    });
    
    if (!subscriptionUser) {
      throw new NotFoundException(`SubscriptionUser with userId ${userId} and subscriptionId ${subscriptionId} not found`);
    }
    
    // Fetch user and subscription details
    const user = await this.prisma.prismaClient.user.findUnique({
      where: { id: subscriptionUser.userId }
    });
    
    const subscription = await this.prisma.prismaClient.subscription.findUnique({
      where: { id: subscriptionUser.subscriptionId }
    });
    
    return { ...subscriptionUser, user, subscription };
  }
}
