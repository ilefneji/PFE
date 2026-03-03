import { Test, TestingModule } from '@nestjs/testing';
import { ActivityProjectsService } from './activity-projects.service';
import { PrismaService } from '../prisma/prisma.service';

describe('ActivityProjectsService', () => {
  let service: ActivityProjectsService;

  beforeEach(async () => {
    const module: TestingModule = await Test.createTestingModule({
      providers: [ActivityProjectsService, PrismaService],
    }).compile();

    service = module.get<ActivityProjectsService>(ActivityProjectsService);
  });

  it('should be defined', () => {
    expect(service).toBeDefined();
  });
});
