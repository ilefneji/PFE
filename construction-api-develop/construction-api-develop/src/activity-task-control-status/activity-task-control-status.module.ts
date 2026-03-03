import { Module } from '@nestjs/common';
import { ActivityTaskControlStatusService } from './activity-task-control-status.service';
import { ActivityTaskControlStatusController } from './activity-task-control-status.controller';
import { PrismaService } from 'src/prisma/prisma.service';
@Module({
  controllers: [ActivityTaskControlStatusController],
  providers: [ActivityTaskControlStatusService,PrismaService],
})
export class ActivityTaskControlStatusModule {}
