import { ApiProperty } from '@nestjs/swagger';
import { IsNotEmpty, IsString, Matches } from 'class-validator';

export class CreatePlanningDto {
  @ApiProperty()
  @IsNotEmpty()
  @IsString()
  @Matches(/^(?!\s+$).*$/, { message: 'Name cannot be only spaces' })
  name: string;

  @ApiProperty({ required: false })
  @IsString()
  @Matches(/^(?!\s+$).*$/, { message: 'Description cannot be only spaces' })
  description: string;

  @ApiProperty({ required: false })
  isActive: boolean;

  @ApiProperty({ required: false })
  parentId: number;

  @ApiProperty({ required: false })
  fileId: number;

  @ApiProperty({ required: false })
  projectId: number;
}