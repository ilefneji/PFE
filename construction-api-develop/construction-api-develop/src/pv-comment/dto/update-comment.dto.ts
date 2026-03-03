import { IsNotEmpty, IsNumber, IsOptional, IsString } from 'class-validator';
import { ApiProperty } from '@nestjs/swagger';

export class UpdateCommentDto {
  @ApiProperty({ description: 'The ID of the comment to update' })
  @IsNumber()
  @IsNotEmpty()
  id: number;

  @ApiProperty({ description: 'The content of the comment' })
  @IsString()
  @IsNotEmpty()
  content: string;

  @ApiProperty({ description: 'The ID of the file to attach to the comment', required: false })
  @IsNumber()
  @IsOptional()
  fileId?: number;
}
