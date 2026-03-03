import { ApiProperty } from '@nestjs/swagger';

export class CreateUserProjectPermissionsDto {
  @ApiProperty()
  projectId: number;

  @ApiProperty()
  permissionSlugs: string[];

  @ApiProperty()
  userId: number;
}