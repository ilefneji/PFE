import { ApiProperty } from '@nestjs/swagger';

export class CreateUserProjectPermissionDto {
  @ApiProperty()
  projectId: number;

  @ApiProperty()
  permissionSlug: string;

  @ApiProperty()
  userId: number;
}