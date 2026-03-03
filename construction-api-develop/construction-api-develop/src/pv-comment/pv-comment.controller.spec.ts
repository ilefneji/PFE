import { Test, TestingModule } from '@nestjs/testing';
import { PvCommentController } from './pv-comment.controller';
import { PvCommentService } from './pv-comment.service';

describe('PvCommentController', () => {
  let controller: PvCommentController;

  beforeEach(async () => {
    const module: TestingModule = await Test.createTestingModule({
      controllers: [PvCommentController],
      providers: [PvCommentService],
    }).compile();

    controller = module.get<PvCommentController>(PvCommentController);
  });

  it('should be defined', () => {
    expect(controller).toBeDefined();
  });
});
