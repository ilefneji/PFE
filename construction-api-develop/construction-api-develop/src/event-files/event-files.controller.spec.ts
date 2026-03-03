import { Test, TestingModule } from '@nestjs/testing';
import { EventFilesController } from './event-files.controller';
import { EventFilesService } from './event-files.service';

describe('EventFilesController', () => {
  let controller: EventFilesController;

  beforeEach(async () => {
    const module: TestingModule = await Test.createTestingModule({
      controllers: [EventFilesController],
      providers: [EventFilesService],
    }).compile();

    controller = module.get<EventFilesController>(EventFilesController);
  });

  it('should be defined', () => {
    expect(controller).toBeDefined();
  });
});
