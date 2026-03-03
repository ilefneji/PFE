import { IsInt, IsBoolean, IsOptional } from 'class-validator';

export class CreateUserSubscriptionDto {
  @IsInt()
  userId: number;

  @IsInt()
  subscriptionId: number;

  @IsBoolean()
  @IsOptional()
  isPaid?: boolean;
}
