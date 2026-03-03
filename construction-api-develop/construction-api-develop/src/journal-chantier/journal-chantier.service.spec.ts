import { Test, TestingModule } from '@nestjs/testing';
import { JournalChantierService } from './journal-chantier.service';

describe('JournalChantierService', () => {
  let service: JournalChantierService;

  beforeEach(async () => {
    const module: TestingModule = await Test.createTestingModule({
      providers: [JournalChantierService],
    }).compile();

    service = module.get<JournalChantierService>(JournalChantierService);
  });

  it('should be defined', () => {
    expect(service).toBeDefined();
  });
});
