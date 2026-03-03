import { Module } from '@nestjs/common';
import { EventSectionsService } from './event-sections.service';
import { EventSectionsController } from './event-sections.controller';
import { PrismaService } from '../prisma/prisma.service';

@Module({
  controllers: [EventSectionsController],
  providers: [EventSectionsService, PrismaService],
})
export class EventSectionsModule {}
