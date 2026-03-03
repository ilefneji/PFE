import { IsNotEmpty, IsNumber } from 'class-validator';
import { ApiProperty } from '@nestjs/swagger';

export class PrintPvCommentDto {
  @ApiProperty({ description: 'The ID of the PV comment to print' })
  @IsNumber()
  @IsNotEmpty()
  pvCommentId: number;
}
