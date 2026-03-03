import { Controller, Get, Post, Body, Patch, Param, Delete, HttpException, HttpStatus, Res } from '@nestjs/common';
import { EventSectionFilesService } from './event-section-files.service';
import { CreateEventSectionFileDto } from './dto/create-event-section-file.dto';
import { UpdateEventSectionFileDto } from './dto/update-event-section-file.dto';
import { ApiBearerAuth, ApiTags } from '@nestjs/swagger';
@ApiTags('event-section-files')
@Controller('event-section-files')
export class EventSectionFilesController {
  constructor(private readonly eventSectionFilesService: EventSectionFilesService) {}

  @Post()
  @ApiBearerAuth('access-token')
  async create(@Body() createEventSectionFileDto: CreateEventSectionFileDto, @Res() res) {
    try {
      const eventSectionFile = await this.eventSectionFilesService.create(createEventSectionFileDto);
      return res.status(HttpStatus.OK).json({ statusCode: HttpStatus.OK, id: eventSectionFile, message: "Event File Created Successfully" });
    } catch (error) {
      throw new HttpException(error.message, HttpStatus.BAD_REQUEST);
    }
  }

  @Get()
  @ApiBearerAuth('access-token')
  async findAll(@Res() res) {
    try {
      const eventSectionFiles = await this.eventSectionFilesService.findAll();
      return res.status(HttpStatus.OK).json({ statusCode: HttpStatus.OK, data: eventSectionFiles });
    } catch (error) {
      throw new HttpException(error.message, HttpStatus.BAD_REQUEST);
    }
  }

  @Get(':id')
  @ApiBearerAuth('access-token')
  async findOne(@Param('id') id: string, @Res() res) {
    try {
      const eventSectionFile = await this.eventSectionFilesService.findOne(+id);
      return res.status(HttpStatus.OK).json({ statusCode: HttpStatus.OK, data: eventSectionFile });
    } catch (error) {
      throw new HttpException(error.message, HttpStatus.BAD_REQUEST);
    }
  }

  @Patch(':id')
  @ApiBearerAuth('access-token')
  async update(@Param('id') id: string, @Body() updateEventSectionFileDto: UpdateEventSectionFileDto, @Res() res) {
    try {
      const eventSectionFile = await this.eventSectionFilesService.update(+id, updateEventSectionFileDto);
      return res.status(HttpStatus.OK).json({ statusCode: HttpStatus.OK, id: eventSectionFile, message: "Event File Updated Successfully"  });
    } catch (error) {
      throw new HttpException(error.message, HttpStatus.BAD_REQUEST);
    }
  }

  @Delete(':id')
  @ApiBearerAuth('access-token')
  async remove(@Param('id') id: string, @Res() res) {
    try {
      const eventSectionFile = await this.eventSectionFilesService.remove(+id);
      return res.status(HttpStatus.OK).json({ statusCode: HttpStatus.OK, id: eventSectionFile, message: "Event File Removed Successfully" });
    } catch (error) {
      throw new HttpException(error.message, HttpStatus.BAD_REQUEST);
    }
  }
}