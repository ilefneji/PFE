import { ApiProperty } from '@nestjs/swagger';
import { IsBoolean, IsInt, IsNotEmpty } from 'class-validator';

export class AddPVUserDto {
  @IsInt()
  @ApiProperty()

  @IsNotEmpty()
  pvId: number;

  @IsInt()
  @ApiProperty()

  @IsNotEmpty()
  userId: number;

  @IsBoolean()
  @IsNotEmpty()
  @ApiProperty()

  approved: boolean;
}
