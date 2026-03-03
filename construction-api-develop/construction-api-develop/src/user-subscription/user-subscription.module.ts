import { Module, forwardRef } from '@nestjs/common';
import { UserSubscriptionService } from './user-subscription.service';
import { UserSubscriptionController } from './user-subscription.controller';
import { SubscriptionsModule } from '../subscriptions/subscriptions.module';
import { PrismaService } from '../prisma/prisma.service';

@Module({
  imports: [forwardRef(() => SubscriptionsModule)],
  controllers: [UserSubscriptionController],
  providers: [UserSubscriptionService, PrismaService],
  exports: [UserSubscriptionService],
})
export class UserSubscriptionModule {}
