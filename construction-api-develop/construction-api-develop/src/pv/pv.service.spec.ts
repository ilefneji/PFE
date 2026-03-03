import { Test, TestingModule } from '@nestjs/testing';
import { PVService } from './pv.service';

describe('PvService', () => {
  let service: PVService;

  beforeEach(async () => {
    const module: TestingModule = await Test.createTestingModule({
      providers: [PVService],
    }).compile();

    service = module.get<PVService>(PVService);
  });

  it('should be defined', () => {
    expect(service).toBeDefined();
  });
});
