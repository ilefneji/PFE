import { Module } from '@nestjs/common';
import { EventItemsService } from './event-items.service';
import { EventItemsController } from './event-items.controller';
import { PrismaService } from '../prisma/prisma.service';

@Module({
  controllers: [EventItemsController],
  providers: [EventItemsService, PrismaService],
})
export class EventItemsModule {}
