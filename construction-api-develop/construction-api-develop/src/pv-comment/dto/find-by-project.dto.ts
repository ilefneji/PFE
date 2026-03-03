import { IsNotEmpty, IsNumber } from 'class-validator';
import { ApiProperty } from '@nestjs/swagger';

export class FindByProjectDto {
  @ApiProperty({ description: 'The ID of the project to filter PV comments by' })
  @IsNumber()
  @IsNotEmpty()
  projectId: number;
}
