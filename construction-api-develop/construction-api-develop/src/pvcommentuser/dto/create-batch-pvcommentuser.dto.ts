import { IsArray, IsEnum, IsNotEmpty, IsNumber, ValidateNested } from 'class-validator';
import { Type } from 'class-transformer';
import { ApiProperty } from '@nestjs/swagger';

class PvCommentUserCreateItem {
  @ApiProperty({ description: 'The ID of the user to associate with the PV Comment' })
  @IsNumber()
  @IsNotEmpty()
  userId: number;

  @ApiProperty({ description: 'The status of the user for this PV Comment', enum: ['present', 'absent', 'excused'], default: 'absent' })
  @IsEnum(['present', 'absent', 'excused'])
  statut?: string;
}

export class CreateBatchPvcommentuserDto {
  @ApiProperty({ description: 'The ID of the PV Comment to associate users with' })
  @IsNumber()
  @IsNotEmpty()
  pvId: number;

  @ApiProperty({ 
    description: 'Array of users to associate with the PV Comment',
    type: [PvCommentUserCreateItem]
  })
  @IsArray()
  @ValidateNested({ each: true })
  @Type(() => PvCommentUserCreateItem)
  users: PvCommentUserCreateItem[];
}
