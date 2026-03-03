import { Module } from '@nestjs/common';
import { ActivityFamiliesService } from './activity-families.service';
import { ActivityFamiliesController } from './activity-families.controller';
import { PrismaService } from '../prisma/prisma.service';

@Module({
  controllers: [ActivityFamiliesController],
  providers: [ActivityFamiliesService, PrismaService],
})
export class ActivityFamiliesModule {}
