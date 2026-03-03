import { Test, TestingModule } from '@nestjs/testing';
import { ActivityTaskControlStatusService } from './activity-task-control-status.service';

describe('ActivityTaskControlStatusService', () => {
  let service: ActivityTaskControlStatusService;

  beforeEach(async () => {
    const module: TestingModule = await Test.createTestingModule({
      providers: [ActivityTaskControlStatusService],
    }).compile();

    service = module.get<ActivityTaskControlStatusService>(ActivityTaskControlStatusService);
  });

  it('should be defined', () => {
    expect(service).toBeDefined();
  });
});
