import { ApiProperty } from '@nestjs/swagger';

export class CreateUserProjectDto {
  @ApiProperty()
  projectId: number;

  @ApiProperty()
  role: string;

  @ApiProperty()
  userId: number;

  @ApiProperty()
  status: string;

}