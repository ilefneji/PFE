import { Module } from '@nestjs/common';
import { UserProjectPermissionsService } from './user-project-permissions.service';
import { UserProjectPermissionsController } from './user-project-permissions.controller';
import { PrismaService } from '../prisma/prisma.service';

@Module({
  controllers: [UserProjectPermissionsController],
  providers: [UserProjectPermissionsService, PrismaService],
})
export class UserProjectPermissionsModule {}
