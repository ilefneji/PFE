import { Module } from '@nestjs/common';
import { ActivityUserService } from './activity-user.service';
import { ActivityUserController } from './activity-user.controller';
import { PrismaService } from '../prisma/prisma.service';
@Module({
  controllers: [ActivityUserController],
  providers: [ActivityUserService,PrismaService],
})
export class ActivityUserModule {}
