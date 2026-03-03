import { Test, TestingModule } from '@nestjs/testing';
import { ActivityProjectsController } from './activity-projects.controller';
import { ActivityProjectsService } from './activity-projects.service';
import { PrismaService } from '../prisma/prisma.service';

describe('ActivityProjectsController', () => {
  let controller: ActivityProjectsController;

  beforeEach(async () => {
    const module: TestingModule = await Test.createTestingModule({
      controllers: [ActivityProjectsController],
      providers: [ActivityProjectsService, PrismaService],
    }).compile();

    controller = module.get<ActivityProjectsController>(ActivityProjectsController);
  });

  it('should be defined', () => {
    expect(controller).toBeDefined();
  });
});
