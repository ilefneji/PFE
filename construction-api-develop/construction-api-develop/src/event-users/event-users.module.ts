import { Module } from '@nestjs/common';
import { EventUsersService } from './event-users.service';
import { EventUsersController } from './event-users.controller';
import { PrismaService } from '../prisma/prisma.service';

@Module({
  controllers: [EventUsersController],
  providers: [EventUsersService, PrismaService],
})
export class EventUsersModule {}
