import { Module } from '@nestjs/common';
import { ProjectsService } from './projects.service';
import { ProjectsController } from './projects.controller';
import { PrismaService } from '../prisma/prisma.service';
import { ActivityProjectsService } from '../activity-projects/activity-projects.service';
import { NotificationService } from 'src/notification/notification.service';
import { MailModule } from '../mail/mail.module';
import { FirebaseModule } from '../firebase/firebase.module';
import { NotificationModule } from 'src/notification/notification.module';
import { ConfigModule } from '../config/config.module';
import { FolderModule } from '../folder/folder.module';
import { FolderService } from '../folder/folder.service';

@Module({
  imports: [MailModule, FirebaseModule, NotificationModule, ConfigModule, FolderModule],
  controllers: [ProjectsController],
  providers: [ProjectsService, PrismaService, ActivityProjectsService, FolderService],
})
export class ProjectsModule {}
