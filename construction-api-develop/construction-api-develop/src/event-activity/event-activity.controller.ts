import { Controller, Get, Post, Body, Patch, Param, Delete } from '@nestjs/common';
import { EventActivityService } from './event-activity.service';
import { CreateEventActivityDto } from './dto/create-event-activity.dto';
import { UpdateEventActivityDto } from './dto/update-event-activity.dto';
import { ApiTags } from '@nestjs/swagger';

@ApiTags('event-activity')
@Controller('event-activity')
export class EventActivityController {
  constructor(private readonly eventActivityService: EventActivityService) {}

  @Post()
  create(@Body() createEventActivityDto: CreateEventActivityDto) {
    return this.eventActivityService.create(createEventActivityDto);
  }

  @Get()
  findAll() {
    return this.eventActivityService.findAll();
  }

  @Get(':id')
  findOne(@Param('id') id: string) {
    return this.eventActivityService.findOne(+id);
  }

  @Patch(':id')
  update(@Param('id') id: string, @Body() updateEventActivityDto: UpdateEventActivityDto) {
    return this.eventActivityService.update(+id, updateEventActivityDto);
  }

  @Delete(':id')
  remove(@Param('id') id: string) {
    return this.eventActivityService.remove(+id);
  }
}
