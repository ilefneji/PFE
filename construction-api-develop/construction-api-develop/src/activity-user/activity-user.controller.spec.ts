import { Test, TestingModule } from '@nestjs/testing';
import { ActivityUserController } from './activity-user.controller';
import { ActivityUserService } from './activity-user.service';

describe('ActivityUserController', () => {
  let controller: ActivityUserController;

  beforeEach(async () => {
    const module: TestingModule = await Test.createTestingModule({
      controllers: [ActivityUserController],
      providers: [ActivityUserService],
    }).compile();

    controller = module.get<ActivityUserController>(ActivityUserController);
  });

  it('should be defined', () => {
    expect(controller).toBeDefined();
  });
});
