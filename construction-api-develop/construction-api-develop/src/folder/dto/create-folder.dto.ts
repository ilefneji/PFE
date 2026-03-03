import { ApiProperty } from "@nestjs/swagger";
import { IsNumber, IsOptional, IsString } from "class-validator";
export class CreateFolderDto {
  @ApiProperty({
    description: 'Name of the folder',
    example: 'Documents',
  })
  @IsString()
  name: string;

  @ApiProperty({
    description: 'ID of the project to which the folder belongs (optional)',
    example: 1,
    required: false,
  })
  @IsOptional()
  @IsNumber()
  projectId?: number; // Optional because a folder may not always belong to a project

  @ApiProperty({
    description: 'ID of the parent folder (optional)',
    example: 1,
    required: false,
  })
  @IsOptional()
  @IsNumber()
  parentId?: number; // Optional for the parent folder, null or undefined means this is a root folder
}