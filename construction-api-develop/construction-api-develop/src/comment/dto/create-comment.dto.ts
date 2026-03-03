import { IsNotEmpty, IsNumber, IsString, IsOptional } from 'class-validator';
import { ApiProperty } from '@nestjs/swagger';

export class CreateCommentDto {
  @ApiProperty({ description: 'The content of the comment' })
  @IsNotEmpty()
  @IsString()
  content: string;

  @ApiProperty({ description: 'The ID of the user who created the comment' })
  @IsNotEmpty()
  @IsNumber()
  userId: number;

  @ApiProperty({ description: 'The ID of the PV comment this comment belongs to' })
  @IsNotEmpty()
  @IsNumber()
  pvCommentId: number;

  @ApiProperty({ description: 'The ID of the file this comment belongs to', required: false })
  @IsNumber()
  @IsOptional()
  fileId?: number;
}
