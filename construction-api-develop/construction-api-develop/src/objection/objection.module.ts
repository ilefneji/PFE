import { Module } from '@nestjs/common';
import { ObjectionService } from './objection.service';
import { ObjectionController } from './objection.controller';
import { PrismaModule } from '../prisma/prisma.module';
import { NotificationModule } from '../notification/notification.module';

@Module({
  imports: [PrismaModule, NotificationModule],
  controllers: [ObjectionController],
  providers: [ObjectionService],
  exports: [ObjectionService],
})
export class ObjectionModule {}
