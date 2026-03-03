
import { ApiProperty } from '@nestjs/swagger';
import { IsEmail, IsNotEmpty, Min, Max, IsNumber } from 'class-validator';

export class ValidateActivationDto {
  @ApiProperty()
  @IsNotEmpty()
  @IsEmail({}, { message: 'Invalid email format' })
  email: string;

  @ApiProperty()
  @IsNotEmpty()
  @IsNumber()
  @Min(1000)
  @Max(9999)
  activationCode: number;

}