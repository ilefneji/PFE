import { Module } from '@nestjs/common';
import { DefectsService } from './defects.service';
import { DefectsController } from './defects.controller';
import { PrismaService } from '../prisma/prisma.service';

@Module({
  controllers: [DefectsController],
  providers: [DefectsService, PrismaService],
})
export class DefectsModule {}
