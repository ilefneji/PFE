import { ApiProperty } from '@nestjs/swagger';
import { CreateActivityProjectDto } from '../../activity-projects/dto/create-activity-project.dto';
import { CreateUserProjectPermissionsDto } from '../../user-project-permissions/dto/create-user-project-permissions.dto';
import { IsNotEmpty, IsString, Matches } from 'class-validator';
import { CreateUserProjectDto } from 'src/user-projects/dto/create-user-project.dto';

export class CreateProjectDto {
  @ApiProperty()
  @IsNotEmpty()
  @IsString()
  @Matches(/^(?!\s+$).*$/, { message: 'Name cannot be only spaces' })
  name: string;

  @ApiProperty({ required: false })
  @IsString()
  @Matches(/^(?!\s+$).*$/, { message: 'Description cannot be only spaces' })
  description: string;


  @ApiProperty({ required: false })
  color: string;

  @ApiProperty({ required: false })
  startDate: Date;

  @ApiProperty({ required: false })
  endDate: Date;

  @ApiProperty({ required: false })
  budget: number;

  @ApiProperty({ required: false })
  @IsString()
  @Matches(/^(?!\s+$).*$/, { message: 'Localisation cannot be only spaces' })
  localisation: string;

  @ApiProperty({ required: false })
  latitude: string;
  
  @ApiProperty({ required: false })
  longitude: string;

  @ApiProperty({ required: false })
  @IsString()
  @Matches(/^(?!\s+$).*$/, { message: 'delai_unity cannot be only spaces' })
  delai_unity: string;

  @ApiProperty({ required: false })
  delai: number;


  @ApiProperty({ required: false })
  parentId: number;

  @ApiProperty({ required: false })
  organizationId: number;

  @ApiProperty({ required: false })
  lotId: number;

  @ApiProperty({ required: false, type: [CreateActivityProjectDto] })
  activityProjects: CreateActivityProjectDto[];

  @ApiProperty({ required: false, type: [CreateUserProjectPermissionsDto] })
  userProjectPermissions: CreateUserProjectPermissionsDto[];

  @ApiProperty({ required: false, type: [CreateUserProjectDto] })
  userProjects: CreateUserProjectDto[];

  @ApiProperty({ type: [Number], required: false })
  listIdPlanning : number[];
}
