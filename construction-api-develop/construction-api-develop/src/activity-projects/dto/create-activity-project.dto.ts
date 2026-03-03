import { ApiProperty } from '@nestjs/swagger';

export class CreateActivityProjectDto {
  @ApiProperty()
  projectId: number;

  @ApiProperty()
  activityId: number;

  @ApiProperty( {required: false })
  defectId: number;

  @ApiProperty({ required: false })
  startDate: Date;

  @ApiProperty({ required: false })
  endDate: Date;

  @ApiProperty({ required: false })
  isActive: Boolean;
}