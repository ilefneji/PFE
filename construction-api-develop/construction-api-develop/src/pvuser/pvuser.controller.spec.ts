import { Test, TestingModule } from '@nestjs/testing';
import { PvuserController } from './pvuser.controller';
import { PvuserService } from './pvuser.service';

describe('PvuserController', () => {
  let controller: PvuserController;

  beforeEach(async () => {
    const module: TestingModule = await Test.createTestingModule({
      controllers: [PvuserController],
      providers: [PvuserService],
    }).compile();

    controller = module.get<PvuserController>(PvuserController);
  });

  it('should be defined', () => {
    expect(controller).toBeDefined();
  });
});
