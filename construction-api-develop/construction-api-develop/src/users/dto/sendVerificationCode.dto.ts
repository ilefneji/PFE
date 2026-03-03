import { ApiProperty } from '@nestjs/swagger';
import { IsEmail, IsNotEmpty, IsString, Matches } from 'class-validator';

export class SendVerificationCodeDto {
  @ApiProperty()
  @IsEmail()
  email: string;

  
  @ApiProperty()
  @IsString()
  @IsNotEmpty()
    password: string;
}