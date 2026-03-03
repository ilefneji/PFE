import { ApiProperty } from '@nestjs/swagger';
import { CreateUserProjectDto } from './create-user-project.dto';

CreateUserProjectDto
export class CreateUserProjectsDto {
  @ApiProperty({ required: false, type: [CreateUserProjectDto] })
  userProjects: CreateUserProjectDto[];
}