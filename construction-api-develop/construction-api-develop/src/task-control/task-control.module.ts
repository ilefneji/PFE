import { Module } from '@nestjs/common';
import { TasksControlService } from './task-control.service';
import { TaskControlController } from './task-control.controller';
import { PrismaService } from 'src/prisma/prisma.service';

@Module({
  controllers: [TaskControlController],
  providers: [TasksControlService,PrismaService],
})
export class TaskControlModule {}
