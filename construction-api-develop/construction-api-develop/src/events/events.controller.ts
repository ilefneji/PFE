import { Controller, Get, Post, Body, Patch, Param, Delete, HttpException, HttpStatus, Res } from '@nestjs/common';
import { EventsService } from './events.service';
import { CreateEventDto } from './dto/create-event.dto';
import { UpdateEventDto } from './dto/update-event.dto';
import { ApiBearerAuth, ApiTags } from '@nestjs/swagger';

@ApiTags('events')
@Controller('events')

export class EventsController {

  constructor(private readonly eventsService: EventsService) {}

  @Post()
  @ApiBearerAuth('access-token')
  async create(@Body() createEventDto: CreateEventDto, @Res() res) {
    try {
      const event = await this.eventsService.create(createEventDto);
      return res.status(HttpStatus.OK).json({ statusCode: HttpStatus.OK, id: event, message: "Event User Created Successfully" });
    } catch (error) {
      throw new HttpException(error.message, HttpStatus.BAD_REQUEST);
    }
  }

  @Get()
  @ApiBearerAuth('access-token')
  async findAll(@Res() res) {
    try {
      const events = await this.eventsService.findAll();
      return res.status(HttpStatus.OK).json({ statusCode: HttpStatus.OK, data: events});
    } catch (error) {
      throw new HttpException(error.message, HttpStatus.BAD_REQUEST);
    }
  }

  @Get(':id')
  @ApiBearerAuth('access-token')
  async findOne(@Param('id') id: string, @Res() res) {
    try {

      const event = await this.eventsService.findOne(+id);
      return res.status(HttpStatus.OK).json({ statusCode: HttpStatus.OK, data: event});
    } catch (error) {
      throw new HttpException(error.message, HttpStatus.BAD_REQUEST);
    }
  }
  @Get('user/:userId')
  @ApiBearerAuth('access-token')
  async findAllByUserId(@Param('userId') userId: string, @Res() res) {
    try {
      const events = await this.eventsService.findAllByUserId(+userId);
      return res.status(HttpStatus.OK).json({ statusCode: HttpStatus.OK, data: events });
    } catch (error) {
      throw new HttpException(error.message, HttpStatus.BAD_REQUEST);
    }
  }
  @Get('project/:projectId')
@ApiBearerAuth('access-token')
async findAllByProjectId(@Param('projectId') projectId: string, @Res() res) {
  try {
    const events = await this.eventsService.findAllByProjectId(+projectId);
    return res.status(HttpStatus.OK).json({ statusCode: HttpStatus.OK, data: events });
  } catch (error) {
    throw new HttpException(error.message, HttpStatus.BAD_REQUEST);
  }
}


  @Patch(':id')
  @ApiBearerAuth('access-token')
  async update(@Param('id') id: string, @Body() updateEventDto: UpdateEventDto, @Res() res) {
    try {
      const event = await this.eventsService.update(+id, updateEventDto);
      return res.status(HttpStatus.OK).json({ statusCode: HttpStatus.OK, id: event, message: "Event User Updated Successfully"});
    } catch (error) {
      throw new HttpException(error.message, HttpStatus.BAD_REQUEST);
    }
  }

  @Delete(':id')
  @ApiBearerAuth('access-token')
  async remove(@Param('id') id: string, @Res() res) {
    try {
      const event = await this.eventsService.remove(+id);
      return res.status(HttpStatus.OK).json({ statusCode: HttpStatus.OK, id: event, message: "Event User Deleted Successfully"});
    } catch (error) {
      throw new HttpException(error.message, HttpStatus.BAD_REQUEST);
    }
  }
}