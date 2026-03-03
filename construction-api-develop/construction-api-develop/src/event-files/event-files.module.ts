import { Module } from '@nestjs/common';
import { EventFilesService } from './event-files.service';
import { EventFilesController } from './event-files.controller';
import { PrismaService } from '../prisma/prisma.service';

@Module({
  controllers: [EventFilesController],
  providers: [EventFilesService, PrismaService],
})
export class EventFilesModule {}
