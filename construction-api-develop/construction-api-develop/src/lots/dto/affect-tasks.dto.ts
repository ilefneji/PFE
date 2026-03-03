import { ApiProperty } from '@nestjs/swagger';
import { IsArray, IsInt, IsNotEmpty } from 'class-validator';

export class AffectTasksDto {
  @ApiProperty({ description: 'IDs of the tasks to affect to the lot', type: [Number] })
  @IsArray()
  @IsInt({ each: true })
  @IsNotEmpty()
  taskIds: number[];
}
