import { IsNotEmpty, IsString, IsEnum, IsOptional } from 'class-validator';
import { ApiProperty } from '@nestjs/swagger';

export enum SocialProvider {
  GOOGLE = 'google',
  MICROSOFT = 'microsoft',
  APPLE = 'apple'
}

export class SocialAuthDto {
  @ApiProperty({
    description: 'The ID token or access token from social provider',
    example: 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...'
  })
  @IsNotEmpty()
  @IsString()
  token: string;

  @ApiProperty({
    description: 'The social provider (google, microsoft, or apple)',
    enum: SocialProvider,
    example: 'google'
  })
  @IsNotEmpty()
  @IsEnum(SocialProvider)
  provider: SocialProvider;

  @ApiProperty({
    description: 'The authorization code (required only for Apple Sign In)',
    required: false,
    example: 'c4de...'
  })
  @IsOptional()
  @IsString()
  authorizationCode?: string;
}
