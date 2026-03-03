import { IsNotEmpty, IsNumber, IsString, IsArray, IsOptional, ValidateNested, IsObject } from 'class-validator';
import { ApiProperty, ApiPropertyOptional } from '@nestjs/swagger';
import { CreateCommentDto } from './create-comment.dto';
import { Type } from 'class-transformer';

export class CreatePvCommentDto {
  @ApiProperty({ description: 'The ID of the user who created the PV comment' })
  @IsNumber()
  @IsNotEmpty()
  userId: number;

  @ApiProperty({ description: 'The ID of the event this PV comment belongs to' })
  @IsNumber()
  @IsNotEmpty()
  eventId: number;

  @ApiPropertyOptional({ description: 'The ID of the project this PV comment belongs to' })
  @IsNumber()
  @IsOptional()
  projectId?: number;

  @ApiProperty({ description: 'The zone of the PV comment' })
  @IsString()
  @IsNotEmpty()
  zone: string;

  @ApiProperty({ description: 'The name of the PV comment' })
  @IsString()
  @IsNotEmpty()
  nom: string;

  @ApiPropertyOptional({ description: 'Optional initial comments', type: () => [CreateCommentDto] })
  @IsOptional()
  @IsArray()
  @ValidateNested({ each: true })
  @Type(() => CreateCommentDto)
  comments?: CreateCommentDto[];

  @ApiPropertyOptional({ description: 'User status associations for this PV comment', type: 'array', items: { type: 'object', properties: { id: { type: 'number' }, status: { type: 'string' } } } })
  @IsOptional()
  @IsArray()
  userStatut?: Array<{
    id: number;
    status: string;
  }>;
}
