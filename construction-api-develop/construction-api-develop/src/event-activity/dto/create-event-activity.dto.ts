import { ApiProperty } from "@nestjs/swagger";

export class CreateEventActivityDto {
    @ApiProperty()
    eventId: number;
    
    @ApiProperty()
    activityId: number;
  }
