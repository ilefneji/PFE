import { Injectable } from '@nestjs/common';
import { CreatePaymentHistoryDto } from './dto/create-payment-history.dto';
import { PrismaService } from '../prisma/prisma.service';
import { PaymentHistory } from './entities/payment-history.entity';
import { Prisma } from '@prisma/client';

@Injectable()
export class PaymentHistoryService {
  constructor(private readonly prisma: PrismaService) {}

  async create(createPaymentHistoryDto: CreatePaymentHistoryDto): Promise<PaymentHistory> {
    // Use type assertion to bypass TypeScript error until Prisma client is regenerated
    return (this.prisma.prismaClient as any).paymentHistory.create({
      data: createPaymentHistoryDto,
    });
  }

  async findAll(): Promise<PaymentHistory[]> {
    // Use type assertion to bypass TypeScript error until Prisma client is regenerated
    return (this.prisma.prismaClient as any).paymentHistory.findMany({
      include: {
        subscription: {
          include: {
            project: true,
            subscriptionUsers: {
              include: {
                user: true
              }
            }
          }
        }
      },
      orderBy: {
        paymentDate: 'desc'
      }
    });
  }

  async findBySubscriptionId(subscriptionId: number): Promise<PaymentHistory[]> {
    // Use type assertion to bypass TypeScript error until Prisma client is regenerated
    return (this.prisma.prismaClient as any).paymentHistory.findMany({
      where: { subscriptionId },
      include: {
        subscription: {
          include: {
            project: true,
            subscriptionUsers: {
              include: {
                user: true
              }
            }
          }
        }
      },
      orderBy: { paymentDate: 'desc' },
    });
  }

  async findOne(id: number): Promise<PaymentHistory> {
    // Use type assertion to bypass TypeScript error until Prisma client is regenerated
    return (this.prisma.prismaClient as any).paymentHistory.findUnique({
      where: { id },
      include: {
        subscription: {
          include: {
            project: true,
            subscriptionUsers: {
              include: {
                user: true
              }
            }
          }
        }
      }
    });
  }
}
