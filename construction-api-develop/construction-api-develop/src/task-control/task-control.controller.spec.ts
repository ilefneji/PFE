import { Test, TestingModule } from '@nestjs/testing';
import { TaskControlController } from './task-control.controller';
import { TaskControlService } from './task-control.service';

describe('TaskControlController', () => {
  let controller: TaskControlController;

  beforeEach(async () => {
    const module: TestingModule = await Test.createTestingModule({
      controllers: [TaskControlController],
      providers: [TaskControlService],
    }).compile();

    controller = module.get<TaskControlController>(TaskControlController);
  });

  it('should be defined', () => {
    expect(controller).toBeDefined();
  });
});
