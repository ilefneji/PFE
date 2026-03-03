import { Module } from '@nestjs/common';
import { PvCommentService } from './pv-comment.service';
import { PvCommentController } from './pv-comment.controller';
import { PrismaService } from 'src/prisma/prisma.service';

@Module({
  controllers: [PvCommentController],
  providers: [PvCommentService,PrismaService],
})
export class PvCommentModule {}
