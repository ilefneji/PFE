import { ApiProperty } from "@nestjs/swagger";
import { IsNumber, IsOptional, IsString } from "class-validator";
export class UpdateFolderDto {
    @ApiProperty({
      description: 'New name of the folder (optional)',
      example: 'Updated Documents',
      required: false,
    })
    @IsOptional()
    @IsString()
    name?: string;
  

  }
