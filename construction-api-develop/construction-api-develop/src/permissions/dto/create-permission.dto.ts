import { ApiProperty } from '@nestjs/swagger';
import { IsNotEmpty, IsString, Matches } from 'class-validator';

export class CreatePermissionDto {
  @ApiProperty()
  @IsNotEmpty()
  @IsString()
  @Matches(/^(?!\s+$).*$/, { message: 'Name cannot be only spaces' })
  name: string;


  @ApiProperty()
  @Matches(/^(?!\s+$).*$/, { message: 'Slug cannot be only spaces' })
  @IsNotEmpty()
  slug: string;
}