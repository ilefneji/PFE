import { Test, TestingModule } from '@nestjs/testing';
import { ActivityTaskControlStatusController } from './activity-task-control-status.controller';
import { ActivityTaskControlStatusService } from './activity-task-control-status.service';

describe('ActivityTaskControlStatusController', () => {
  let controller: ActivityTaskControlStatusController;

  beforeEach(async () => {
    const module: TestingModule = await Test.createTestingModule({
      controllers: [ActivityTaskControlStatusController],
      providers: [ActivityTaskControlStatusService],
    }).compile();

    controller = module.get<ActivityTaskControlStatusController>(ActivityTaskControlStatusController);
  });

  it('should be defined', () => {
    expect(controller).toBeDefined();
  });
});
