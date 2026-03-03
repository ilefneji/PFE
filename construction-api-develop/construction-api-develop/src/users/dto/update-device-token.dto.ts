import { IsNotEmpty, IsString } from 'class-validator';
import { ApiProperty } from '@nestjs/swagger';

export class UpdateDeviceTokenDto {
  @ApiProperty({
    description: 'The ID token or access token from social provider',
    example: 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...'
  })
  @IsNotEmpty()
  @IsString()
  deviceToken: string;

  @ApiProperty({
    description: 'User ID',
    example: '60d21b4667d0d8992e610c85'
  })
  @IsNotEmpty()
  idUser: number;
}
