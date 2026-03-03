import { ApiProperty } from '@nestjs/swagger';
import { IsInt, IsOptional, Max, Min } from 'class-validator';
import { Type } from 'class-transformer';

export class FilterJournalDto {
  @ApiProperty({ description: 'Filter by month', required: false })
  @IsOptional()
  @IsInt()
  @Min(1)
  @Max(12)
  @Type(() => Number)
  mois?: number;

  @ApiProperty({ description: 'Filter by year', required: false })
  @IsOptional()
  @IsInt()
  @Min(2000)
  @Type(() => Number)
  annee?: number;

  @ApiProperty({ description: 'Filter by day', required: false })
  @IsOptional()
  @IsInt()
  @Min(1)
  @Max(31)
  @Type(() => Number)
  jour?: number;
}
