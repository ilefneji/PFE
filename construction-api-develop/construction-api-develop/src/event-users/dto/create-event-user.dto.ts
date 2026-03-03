import { ApiProperty } from "@nestjs/swagger";

export class CreateEventUserDto {
  @ApiProperty()
  userId: number;
  
  @ApiProperty()
  eventId: number;
}