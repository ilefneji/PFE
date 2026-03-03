import { Test, TestingModule } from '@nestjs/testing';
import { ObjectionService } from './objection.service';

describe('ObjectionService', () => {
  let service: ObjectionService;

  beforeEach(async () => {
    const module: TestingModule = await Test.createTestingModule({
      providers: [ObjectionService],
    }).compile();

    service = module.get<ObjectionService>(ObjectionService);
  });

  it('should be defined', () => {
    expect(service).toBeDefined();
  });
});
