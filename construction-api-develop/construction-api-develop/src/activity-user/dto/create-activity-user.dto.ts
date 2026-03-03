import { IsInt, IsNotEmpty } from 'class-validator';

export class CreateActivityUserDto {
  @IsInt()
  @IsNotEmpty()
  activityId: number;

  @IsInt()
  @IsNotEmpty()
  userId: number;
}
