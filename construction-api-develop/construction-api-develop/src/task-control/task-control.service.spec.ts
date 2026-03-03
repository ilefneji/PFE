import { Test, TestingModule } from '@nestjs/testing';
import { TasksControlService } from './task-control.service';

describe('TaskControlService', () => {
  let service: TasksControlService;

  beforeEach(async () => {
    const module: TestingModule = await Test.createTestingModule({
      providers: [TasksControlService],
    }).compile();

    service = module.get<TasksControlService>(TasksControlService);
  });

  it('should be defined', () => {
    expect(service).toBeDefined();
  });
});
