import { Test, TestingModule } from '@nestjs/testing';
import { EventSectionsController } from './event-sections.controller';
import { EventSectionsService } from './event-sections.service';

describe('EventSectionsController', () => {
  let controller: EventSectionsController;

  beforeEach(async () => {
    const module: TestingModule = await Test.createTestingModule({
      controllers: [EventSectionsController],
      providers: [EventSectionsService],
    }).compile();

    controller = module.get<EventSectionsController>(EventSectionsController);
  });

  it('should be defined', () => {
    expect(controller).toBeDefined();
  });
});
