// change-password.dto.ts
import { IsNotEmpty, IsString,  } from 'class-validator';
import { ApiProperty } from '@nestjs/swagger';

export class ChangePasswordDto {
  @IsNotEmpty()
  @ApiProperty()

  @IsString()
  oldPassword: string;

  @IsNotEmpty()
  @ApiProperty()

  newPassword: string;
  @ApiProperty()

  @IsNotEmpty()
  userId: number; // Assuming userId is a number
}
