import { Test, TestingModule } from '@nestjs/testing';
import { PvCommentService } from './pv-comment.service';

describe('PvCommentService', () => {
  let service: PvCommentService;

  beforeEach(async () => {
    const module: TestingModule = await Test.createTestingModule({
      providers: [PvCommentService],
    }).compile();

    service = module.get<PvCommentService>(PvCommentService);
  });

  it('should be defined', () => {
    expect(service).toBeDefined();
  });
});
