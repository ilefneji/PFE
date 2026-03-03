import { IsNotEmpty, IsString } from 'class-validator';
import { ApiProperty } from '@nestjs/swagger';

export class AppleAuthDto {
  @ApiProperty({
    description: 'Apple identity token from Sign in with Apple',
    example: 'eyJraWQiOiJXNldjT0...',
    required: true
  })
  @IsNotEmpty()
  @IsString()
  token: string;

  @ApiProperty({
    description: 'Apple authorization code from Sign in with Apple',
    example: 'c6ce59daa958d...',
    required: true
  })
  @IsNotEmpty()
  @IsString()
  authorizationCode: string;
}
