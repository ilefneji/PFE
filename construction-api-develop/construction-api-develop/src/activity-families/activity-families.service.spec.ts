import { Test, TestingModule } from '@nestjs/testing';
import { ActivityFamiliesService } from './activity-families.service';
import { PrismaService } from '../prisma/prisma.service';

describe('ActivityFamiliesService', () => {
  let service: ActivityFamiliesService;

  beforeEach(async () => {
    const module: TestingModule = await Test.createTestingModule({
      providers: [ActivityFamiliesService, PrismaService],
    }).compile();

    service = module.get<ActivityFamiliesService>(ActivityFamiliesService);
  });

  it('should be defined', () => {
    expect(service).toBeDefined();
  });
});
