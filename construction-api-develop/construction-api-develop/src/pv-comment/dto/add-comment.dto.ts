import { IsNotEmpty, IsNumber, IsOptional, IsString } from 'class-validator';
import { ApiProperty } from '@nestjs/swagger';

export class AddCommentDto {
  @ApiProperty({ description: 'The content of the comment' })
  @IsString()
  @IsNotEmpty()
  content: string;

  @ApiProperty({ description: 'The ID of the user who created the comment' })
  @IsNumber()
  @IsNotEmpty()
  userId: number;
  
  @ApiProperty({ description: 'The ID of the PV comment this comment belongs to' })
  @IsNumber()
  @IsNotEmpty()
  pvCommentId: number;

 @ApiProperty({ description: 'The ID of the file this comment belongs to', required: false })
   @IsNumber()
   @IsOptional()
   fileId?: number;
}
