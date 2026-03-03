import { IsNotEmpty, IsString } from 'class-validator';
import { ApiProperty } from '@nestjs/swagger';

export class MicrosoftAuthDto {
  @ApiProperty({
    description: 'Microsoft access token from Microsoft authentication',
    example: 'EwBIA8l6BAAUkj1...',
    required: true
  })
  @IsNotEmpty()
  @IsString()
  token: string;
}
