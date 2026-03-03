import { Test, TestingModule } from '@nestjs/testing';
import { JournalChantierController } from './journal-chantier.controller';
import { JournalChantierService } from './journal-chantier.service';

describe('JournalChantierController', () => {
  let controller: JournalChantierController;

  beforeEach(async () => {
    const module: TestingModule = await Test.createTestingModule({
      controllers: [JournalChantierController],
      providers: [JournalChantierService],
    }).compile();

    controller = module.get<JournalChantierController>(JournalChantierController);
  });

  it('should be defined', () => {
    expect(controller).toBeDefined();
  });
});
