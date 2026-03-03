import { IsInt, IsOptional } from 'class-validator';

export class UpdateActivityUserDto {
  @IsInt()
  @IsOptional()
  activityId?: number;

  @IsInt()
  @IsOptional()
  userId?: number;
}
