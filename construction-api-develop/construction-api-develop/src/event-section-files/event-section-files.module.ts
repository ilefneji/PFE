import { Module } from '@nestjs/common';
import { EventSectionFilesService } from './event-section-files.service';
import { EventSectionFilesController } from './event-section-files.controller';
import { PrismaService } from '../prisma/prisma.service';

@Module({
  controllers: [EventSectionFilesController],
  providers: [EventSectionFilesService, PrismaService],
})
export class EventSectionFilesModule {}
