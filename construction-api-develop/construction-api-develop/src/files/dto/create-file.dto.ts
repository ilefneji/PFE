import { ApiProperty } from "@nestjs/swagger";
import { IsNumber, IsOptional, IsString } from "class-validator";

export class CreateFileDto {
    @ApiProperty({
      description: 'Name of the file',
      example: 'example.txt',
    })
    @IsString()
    name: string;
  
    @IsString()
    path: string;
    @IsString()
    size: string;
    @ApiProperty({
      description: 'ID of the folder to which the file belongs (optional)',
      example: 1,
      required: false,
    })
    @IsOptional()
    @IsNumber()
    folderId?: number; // Optional because a file may not belong to a folder initially
  }