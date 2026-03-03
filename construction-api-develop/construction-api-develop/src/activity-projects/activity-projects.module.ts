import { Module } from '@nestjs/common';
import { ActivityProjectsService } from './activity-projects.service';
import { ActivityProjectsController } from './activity-projects.controller';
import { PrismaService } from '../prisma/prisma.service';

@Module({
  controllers: [ActivityProjectsController],
  providers: [ActivityProjectsService, PrismaService],
})
export class ActivityProjectsModule {}
