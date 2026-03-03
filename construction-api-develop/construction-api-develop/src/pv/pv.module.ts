import { Module } from '@nestjs/common';
import { PVService } from './pv.service';
import { PVController } from './pv.controller';
import { PrismaService } from '../prisma/prisma.service';
import { NotificationModule } from '../notification/notification.module';
import { MailModule } from '../mail/mail.module';

@Module({
  imports: [NotificationModule, MailModule],
  controllers: [PVController],
  providers: [PVService, PrismaService],
})
export class PvModule {}
