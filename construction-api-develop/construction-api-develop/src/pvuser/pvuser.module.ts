import { Module } from '@nestjs/common';
import { PVUserController } from './pvuser.controller';
import { PVUserService } from './pvuser.service';
import { PrismaService } from 'src/prisma/prisma.service';


@Module({
  controllers: [PVUserController],
  providers: [PVUserService,PrismaService],
})
export class PvuserModule {}
