import { IsInt, IsString, IsOptional } from 'class-validator';

export class CreateActivityTaskControlStatusDto {
  @IsInt()
  activityId: number;

  @IsInt()
  taskControlId: number;

  @IsString()
  @IsOptional()
  status?: string;
}
