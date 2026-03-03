import { Test, TestingModule } from '@nestjs/testing';
import { PvcommentuserService } from './pvcommentuser.service';

describe('PvcommentuserService', () => {
  let service: PvcommentuserService;

  beforeEach(async () => {
    const module: TestingModule = await Test.createTestingModule({
      providers: [PvcommentuserService],
    }).compile();

    service = module.get<PvcommentuserService>(PvcommentuserService);
  });

  it('should be defined', () => {
    expect(service).toBeDefined();
  });
});
