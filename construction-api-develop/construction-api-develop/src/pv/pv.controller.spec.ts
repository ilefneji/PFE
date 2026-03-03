import { Test, TestingModule } from '@nestjs/testing';
import { PVController } from './pv.controller';
import { PVService } from './pv.service';

describe('PvController', () => {
  let controller: PVController;

  beforeEach(async () => {
    const module: TestingModule = await Test.createTestingModule({
      controllers: [PVController],
      providers: [PVService],
    }).compile();

    controller = module.get<PVController>(PVController);
  });

  it('should be defined', () => {
    expect(controller).toBeDefined();
  });
});
