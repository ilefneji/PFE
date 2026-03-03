import { ApiProperty } from '@nestjs/swagger';

export class CreateEventFileDto {
  @ApiProperty()
  fileId: number;
  
  @ApiProperty()
  eventId: number;
}