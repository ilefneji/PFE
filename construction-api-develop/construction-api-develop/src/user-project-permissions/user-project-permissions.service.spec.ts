import { Test, TestingModule } from '@nestjs/testing';
import { UserProjectPermissionsService } from './user-project-permissions.service';
import { PrismaService } from '../prisma/prisma.service';

describe('UserProjectPermissionsService', () => {
  let service: UserProjectPermissionsService;

  beforeEach(async () => {
    const module: TestingModule = await Test.createTestingModule({
      providers: [UserProjectPermissionsService, PrismaService],
    }).compile();

    service = module.get<UserProjectPermissionsService>(UserProjectPermissionsService);
  });

  it('should be defined', () => {
    expect(service).toBeDefined();
  });
});
