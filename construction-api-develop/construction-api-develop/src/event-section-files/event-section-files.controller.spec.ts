import { Test, TestingModule } from '@nestjs/testing';
import { EventSectionFilesController } from './event-section-files.controller';
import { EventSectionFilesService } from './event-section-files.service';

describe('EventSectionFilesController', () => {
  let controller: EventSectionFilesController;

  beforeEach(async () => {
    const module: TestingModule = await Test.createTestingModule({
      controllers: [EventSectionFilesController],
      providers: [EventSectionFilesService],
    }).compile();

    controller = module.get<EventSectionFilesController>(EventSectionFilesController);
  });

  it('should be defined', () => {
    expect(controller).toBeDefined();
  });
});
