import { ApiProperty } from "@nestjs/swagger";
import { IsArray, IsInt, IsOptional, IsString } from "class-validator";

export class UpdateTaskControlDto {
  @ApiProperty()

  @IsOptional()
  @IsString()
  name?: string;
  @ApiProperty()

  @IsOptional()
  @IsString()
  description?: string;
  @ApiProperty()

  @IsOptional()
  @IsString()
  referencePath?: string;
  @ApiProperty()

  @IsOptional()
  status?: string;
  @ApiProperty()

  @IsOptional()
  @IsInt()
  parentId?: number; // ID of the parent TaskControl, if any
  @ApiProperty()

  @IsOptional()
  @IsArray()
  @IsInt({ each: true })
  taskIds?: number[]; // array of Task IDs to associate with the TaskControl
}