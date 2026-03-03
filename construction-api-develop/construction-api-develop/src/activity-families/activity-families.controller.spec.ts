import { Test, TestingModule } from '@nestjs/testing';
import { ActivityFamiliesController } from './activity-families.controller';
import { ActivityFamiliesService } from './activity-families.service';
import { PrismaService } from '../prisma/prisma.service';

describe('ActivityFamiliesController', () => {
  let controller: ActivityFamiliesController;

  beforeEach(async () => {
    const module: TestingModule = await Test.createTestingModule({
      controllers: [ActivityFamiliesController],
      providers: [ActivityFamiliesService, PrismaService],
    }).compile();

    controller = module.get<ActivityFamiliesController>(ActivityFamiliesController);
  });

  it('should be defined', () => {
    expect(controller).toBeDefined();
  });
});
