import { Module } from '@nestjs/common';
import { LotsService } from './lots.service';
import { LotsController } from './lots.controller';
import { PrismaService } from 'src/prisma/prisma.service';

@Module({
  controllers: [LotsController],
  providers: [LotsService, PrismaService],
  exports: [LotsService],
})
export class LotsModule {}
