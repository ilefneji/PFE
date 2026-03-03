import { Test, TestingModule } from '@nestjs/testing';
import { EventSectionFilesService } from './event-section-files.service';

describe('EventSectionFilesService', () => {
  let service: EventSectionFilesService;

  beforeEach(async () => {
    const module: TestingModule = await Test.createTestingModule({
      providers: [EventSectionFilesService],
    }).compile();

    service = module.get<EventSectionFilesService>(EventSectionFilesService);
  });

  it('should be defined', () => {
    expect(service).toBeDefined();
  });
});
