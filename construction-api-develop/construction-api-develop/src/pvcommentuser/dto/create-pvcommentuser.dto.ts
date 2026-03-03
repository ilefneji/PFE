import { IsNotEmpty, IsNumber, IsString, IsOptional } from 'class-validator';
import { ApiProperty } from '@nestjs/swagger';

export class CreatePvcommentuserDto {
  @ApiProperty({ description: 'The ID of the user' })
  @IsNumber()
  @IsNotEmpty()
  userId: number;

  @ApiProperty({ description: 'The ID of the PV comment' })
  @IsNumber()
  @IsNotEmpty()
  pvId: number;

  @ApiProperty({ description: 'The status of the user for this PV comment', default: 'absent' })
  @IsString()
  @IsOptional()
  statut?: string;
}
