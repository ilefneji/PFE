import { Test, TestingModule } from '@nestjs/testing';
import { EventFilesService } from './event-files.service';

describe('EventFilesService', () => {
  let service: EventFilesService;

  beforeEach(async () => {
    const module: TestingModule = await Test.createTestingModule({
      providers: [EventFilesService],
    }).compile();

    service = module.get<EventFilesService>(EventFilesService);
  });

  it('should be defined', () => {
    expect(service).toBeDefined();
  });
});
