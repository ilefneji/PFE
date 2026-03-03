import { Test, TestingModule } from '@nestjs/testing';
import { PvuserService } from './pvuser.service';

describe('PvuserService', () => {
  let service: PvuserService;

  beforeEach(async () => {
    const module: TestingModule = await Test.createTestingModule({
      providers: [PvuserService],
    }).compile();

    service = module.get<PvuserService>(PvuserService);
  });

  it('should be defined', () => {
    expect(service).toBeDefined();
  });
});
