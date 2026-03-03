import { Test, TestingModule } from '@nestjs/testing';
import { UserProjectPermissionsController } from './user-project-permissions.controller';
import { UserProjectPermissionsService } from './user-project-permissions.service';
import { PrismaService } from '../prisma/prisma.service';

describe('UserProjectPermissionsController', () => {
  let controller: UserProjectPermissionsController;

  beforeEach(async () => {
    const module: TestingModule = await Test.createTestingModule({
      controllers: [UserProjectPermissionsController],
      providers: [UserProjectPermissionsService, PrismaService],
    }).compile();

    controller = module.get<UserProjectPermissionsController>(UserProjectPermissionsController);
  });

  it('should be defined', () => {
    expect(controller).toBeDefined();
  });
});
