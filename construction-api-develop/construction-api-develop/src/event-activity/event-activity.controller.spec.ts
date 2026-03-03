import { Test, TestingModule } from '@nestjs/testing';
import { EventActivityController } from './event-activity.controller';
import { EventActivityService } from './event-activity.service';

describe('EventActivityController', () => {
  let controller: EventActivityController;

  beforeEach(async () => {
    const module: TestingModule = await Test.createTestingModule({
      controllers: [EventActivityController],
      providers: [EventActivityService],
    }).compile();

    controller = module.get<EventActivityController>(EventActivityController);
  });

  it('should be defined', () => {
    expect(controller).toBeDefined();
  });
});
