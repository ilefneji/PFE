import { Test, TestingModule } from '@nestjs/testing';
import { PvcommentuserController } from './pvcommentuser.controller';
import { PvcommentuserService } from './pvcommentuser.service';

describe('PvcommentuserController', () => {
  let controller: PvcommentuserController;

  beforeEach(async () => {
    const module: TestingModule = await Test.createTestingModule({
      controllers: [PvcommentuserController],
      providers: [PvcommentuserService],
    }).compile();

    controller = module.get<PvcommentuserController>(PvcommentuserController);
  });

  it('should be defined', () => {
    expect(controller).toBeDefined();
  });
});
