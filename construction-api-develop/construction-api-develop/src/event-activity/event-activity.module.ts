import { Module } from '@nestjs/common';
import { EventActivityService } from './event-activity.service';
import { EventActivityController } from './event-activity.controller';
import { PrismaService } from '../prisma/prisma.service';

@Module({
  controllers: [EventActivityController],
  providers: [EventActivityService,PrismaService],
})
export class EventActivityModule {}
