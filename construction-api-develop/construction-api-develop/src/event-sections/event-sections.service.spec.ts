import { Test, TestingModule } from '@nestjs/testing';
import { EventSectionsService } from './event-sections.service';

describe('EventSectionsService', () => {
  let service: EventSectionsService;

  beforeEach(async () => {
    const module: TestingModule = await Test.createTestingModule({
      providers: [EventSectionsService],
    }).compile();

    service = module.get<EventSectionsService>(EventSectionsService);
  });

  it('should be defined', () => {
    expect(service).toBeDefined();
  });
});
