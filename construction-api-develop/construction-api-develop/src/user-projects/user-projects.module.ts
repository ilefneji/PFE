import { Module } from '@nestjs/common';
import { UserProjectsService } from './user-projects.service';
import { UserProjectsController } from './user-projects.controller';
import { PrismaService } from '../prisma/prisma.service';
import { MailService } from '../mail/mail.service';
import { NotificationModule } from '../notification/notification.module';

@Module({
  imports: [NotificationModule],
  controllers: [UserProjectsController],
  providers: [UserProjectsService, PrismaService, MailService],
})
export class UserProjectsModule {}
