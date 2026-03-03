import { ApiProperty } from '@nestjs/swagger';
import { IsNotEmpty, IsString, Matches } from 'class-validator';

export class CreateEventItemDto {
  @ApiProperty()
  @IsNotEmpty()
  @IsString()
  @Matches(/^(?!\s+$).*$/, { message: 'Name cannot be only spaces' })
  name: string;

  @ApiProperty({ required: false })
  @IsString()
  @Matches(/^(?!\s+$).*$/, { message: 'Description cannot be only spaces' })
  description: string;
  
  @ApiProperty()
  eventId: number;

  @ApiProperty()
  zoneId: number;

  @ApiProperty()
  activityId: number;

  @ApiProperty()
  controlId: number;

  @ApiProperty()
  defectId: number;

  @ApiProperty()
  order: number;
}
