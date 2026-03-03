import { ApiProperty } from '@nestjs/swagger';
import { IsNotEmpty, IsString, IsOptional, IsInt } from 'class-validator';

export class CreateZoneDto {
  @ApiProperty({ description: 'Zone name', example: 'Building A' })
  @IsNotEmpty()
  @IsString()
  name: string;

  @ApiProperty({ description: 'Zone description', example: 'North wing of the building', required: false })
  @IsOptional()
  @IsString()
  description?: string;

  @ApiProperty({ description: 'File ID', required: false })
  @IsOptional()
  @IsInt()
  fileId?: number;

  @ApiProperty({ description: 'Project ID', example: 1 })
  @IsNotEmpty()
  @IsInt()
  projectId: number;
}
