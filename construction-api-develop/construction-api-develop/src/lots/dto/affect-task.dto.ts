import { ApiProperty } from '@nestjs/swagger';
import { IsInt, IsNotEmpty } from 'class-validator';

export class AffectTaskDto {
  @ApiProperty({ description: 'ID of the task to affect to the lot' })
  @IsInt()
  @IsNotEmpty()
  taskId: number;
}
