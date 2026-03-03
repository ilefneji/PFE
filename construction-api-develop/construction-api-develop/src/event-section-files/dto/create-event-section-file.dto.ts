import { ApiProperty } from '@nestjs/swagger';

export class CreateEventSectionFileDto {
  @ApiProperty()
  fileId: number;

  @ApiProperty()
  eventSectionId: number;
}