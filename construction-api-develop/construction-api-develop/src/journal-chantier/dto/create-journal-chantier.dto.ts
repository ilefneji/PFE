import { ApiProperty } from '@nestjs/swagger';
import { IsInt, IsNotEmpty, IsOptional, IsString, Max, Min } from 'class-validator';

export class CreateJournalChantierDto {
  @ApiProperty({ example: 15 })
  @IsInt()
  @Min(1)
  @Max(31)
  @IsNotEmpty()
  jour: number;

  @ApiProperty({ example: 9 })
  @IsInt()
  @Min(1)
  @Max(12)
  @IsNotEmpty()
  mois: number;

  @ApiProperty({ example: 2025 })
  @IsInt()
  @Min(2000)
  @IsNotEmpty()
  annee: number;

  @ApiProperty({ example: 'N/A', required: false })
  @IsString()
  @IsOptional()
  meteo?: string;

  @ApiProperty({ required: false })
  @IsString()
  @IsOptional()
  accidents?: string;

  @ApiProperty({ required: false })
  @IsString()
  @IsOptional()
  materiaux?: string;

  @ApiProperty({ required: false })
  @IsString()
  @IsOptional()
  essaisControle?: string;

  @ApiProperty({ required: false })
  @IsString()
  @IsOptional()
  experience?: string;

  @ApiProperty({ required: false })
  @IsString()
  @IsOptional()
  observations?: string;

  @ApiProperty({ required: false, description: 'Latitude' })
  @IsOptional()
  latitude?: number;

  @ApiProperty({ required: false, description: 'Longitude' })
  @IsOptional()
  longitude?: number;
}