import { ApiProperty } from '@nestjs/swagger';
import { IsEmail, IsNotEmpty, IsString, Matches } from 'class-validator';
import { CreateUserProjectPermissionsDto } from '../../user-project-permissions/dto/create-user-project-permissions.dto';

export class CreateUserDto {
  @ApiProperty()
  @IsString()
  @Matches(/^(?!\s+$).*$/, { message: 'Firstname cannot be only spaces' })
  firstname: string

  @ApiProperty()
  @Matches(/^(?!\s+$).*$/, { message: 'Lastname cannot be only spaces' })
  lastname: string

  @ApiProperty()
  function: string

  @ApiProperty()
  @IsNotEmpty()
  @IsEmail({}, { message: 'Invalid email format' })
  email: string

  @ApiProperty({ required: false })
  phone: string
  
  @ApiProperty({ required: false })
  resetToken: string

  @ApiProperty()
  @IsString()
  @IsNotEmpty()
  
  
    password: string;

  @ApiProperty({ required: false })
  imageId: number

  @ApiProperty({ required: false })
  organizationId: number

  @ApiProperty({ required: false, type: [CreateUserProjectPermissionsDto] })
  userProjectPermissions: CreateUserProjectPermissionsDto[];

}