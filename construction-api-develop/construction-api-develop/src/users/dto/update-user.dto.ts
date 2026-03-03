import { ApiProperty } from '@nestjs/swagger';
import { IsString, Matches } from 'class-validator';

export class UpdateUserDto {
  @ApiProperty()
  @IsString()
  @Matches(/^(?!\s+$).*$/, { message: 'Firstname cannot be only spaces' })
  firstname: string

  @ApiProperty()
  @Matches(/^(?!\s+$).*$/, { message: 'Lastname cannot be only spaces' })
  lastname: string

  @ApiProperty()
  function: string

  @ApiProperty({ required: false })
  phone: string
  
  @ApiProperty({ required: false })
  imageId: number

  @ApiProperty({ required: false })
  organizationId: number

  @ApiProperty({ required: false })
  isActive: boolean
}