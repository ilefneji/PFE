import { Module } from '@nestjs/common';
import { PlanningsService } from './plannings.service';
import { PlanningsController } from './plannings.controller';
import { PrismaService } from '../prisma/prisma.service';

@Module({
  controllers: [PlanningsController],
  providers: [PlanningsService, PrismaService],
})
export class PlanningsModule {}
