import { Module, forwardRef } from '@nestjs/common';
import { SubscriptionsService } from './subscriptions.service';
import { SubscriptionsController } from './subscriptions.controller';
import { PrismaService } from '../prisma/prisma.service';
import { UserSubscriptionModule } from '../user-subscription/user-subscription.module';
import { ConfigModule } from '../config/config.module';
import { PaymentHistoryModule } from '../payment-history/payment-history.module';
import { NotificationModule } from '../notification/notification.module';
import { SubscriptionCodesService } from './subscription-codes.service';
import { SubscriptionCodesController } from './subscription-codes.controller';
import { SubscriptionCodeUtils } from './subscription-code.utils';
import { MailService } from '../mail/mail.service';

@Module({
  imports: [forwardRef(() => UserSubscriptionModule), ConfigModule, PaymentHistoryModule, NotificationModule],
  controllers: [SubscriptionsController, SubscriptionCodesController],
  providers: [SubscriptionsService, PrismaService, SubscriptionCodesService, SubscriptionCodeUtils, MailService],
  exports: [SubscriptionsService, SubscriptionCodesService],
})
export class SubscriptionsModule {}
