import { Module } from '@nestjs/common';
import { PvcommentuserService } from './pvcommentuser.service';
import { PvcommentuserController } from './pvcommentuser.controller';
import { PrismaService } from '../prisma/prisma.service';

@Module({
  controllers: [PvcommentuserController],
  providers: [PvcommentuserService,PrismaService],
})
export class PvcommentuserModule {}
