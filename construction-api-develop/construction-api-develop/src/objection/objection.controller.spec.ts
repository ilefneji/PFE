import { Test, TestingModule } from '@nestjs/testing';
import { ObjectionController } from './objection.controller';
import { ObjectionService } from './objection.service';

describe('ObjectionController', () => {
  let controller: ObjectionController;

  beforeEach(async () => {
    const module: TestingModule = await Test.createTestingModule({
      controllers: [ObjectionController],
      providers: [ObjectionService],
    }).compile();

    controller = module.get<ObjectionController>(ObjectionController);
  });

  it('should be defined', () => {
    expect(controller).toBeDefined();
  });
});
