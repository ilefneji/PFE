import { ApiProperty } from '@nestjs/swagger';
import { IsBoolean, IsInt, IsNotEmpty } from 'class-validator';

export class AddUserToPVDto {
  @ApiProperty()
  @IsInt()
  @IsNotEmpty()
  userId: number;
  @ApiProperty()

  @IsBoolean()
  @IsNotEmpty()
  approved: boolean;
}
