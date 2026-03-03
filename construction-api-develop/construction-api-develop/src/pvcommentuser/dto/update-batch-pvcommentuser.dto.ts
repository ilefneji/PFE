import { IsArray, IsEnum, IsNotEmpty, IsNumber, ValidateNested } from 'class-validator';
import { Type } from 'class-transformer';
import { ApiProperty } from '@nestjs/swagger';

class PvCommentUserItem {
  @ApiProperty({ description: 'The ID of the PVCommentUser to update' })
  @IsNumber()
  @IsNotEmpty()
  id: number;

  @ApiProperty({ description: 'The status of the user for this PV Comment', enum: ['present', 'absent', 'excused'] })
  @IsEnum(['present', 'absent', 'excused'])
  @IsNotEmpty()
  statut: string;
}

export class UpdateBatchPvcommentuserDto {
  @ApiProperty({ 
    description: 'Array of PVCommentUser items to update',
    type: [PvCommentUserItem]
  })
  @IsArray()
  @ValidateNested({ each: true })
  @Type(() => PvCommentUserItem)
  items: PvCommentUserItem[];
}
