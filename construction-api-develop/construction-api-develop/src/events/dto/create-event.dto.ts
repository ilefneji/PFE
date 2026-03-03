import { ApiProperty } from '@nestjs/swagger';

import { CreateEventFileDto } from '../../event-files/dto/create-event-file.dto';

import { CreateEventSectionDto } from '../../event-sections/dto/create-event-section.dto';

import { CreateEventUserDto } from '../../event-users/dto/create-event-user.dto';

import { IsNotEmpty, IsString, Matches } from 'class-validator';
import { Activity } from 'src/activities/entities/activity.entity';
import { CreateEventActivityDto } from 'src/event-activity/dto/create-event-activity.dto';



export class CreateEventDto {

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
  @IsString()
  @Matches(/^(?!\s+$).*$/, { message: 'Description cannot be only spaces' })
  zone: string;

  @ApiProperty()
  userId: number;

  @ApiProperty()
  projectId: number;

  @ApiProperty()
  date: Date;

  @ApiProperty()
  startHour: string;
  @ApiProperty()
  endHour: string;


  @ApiProperty({ required: false, type: [CreateEventUserDto] })
  eventUsers: CreateEventUserDto[];

  @ApiProperty({ required: false, type: [CreateEventActivityDto] })
  eventActivities: CreateEventActivityDto[];

  @ApiProperty({ required: false, type: [CreateEventSectionDto] })
  eventSections: CreateEventSectionDto[];

}