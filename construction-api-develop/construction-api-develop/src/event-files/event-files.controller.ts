import { Controller, Get, Post, Body, Patch, Param, Delete, HttpException, HttpStatus, Res } from '@nestjs/common';
import { EventFilesService } from './event-files.service';
import { CreateEventFileDto } from './dto/create-event-file.dto';
import { UpdateEventFileDto } from './dto/update-event-file.dto';
import { ApiBearerAuth, ApiTags } from '@nestjs/swagger';
@ApiTags('event-files')
@Controller('event-files')
export class EventFilesController {
  constructor(private readonly eventFilesService: EventFilesService) {}

  @Post()
  @ApiBearerAuth('access-token')
  async create(@Body() createEventFileDto: CreateEventFileDto, @Res() res) {
    try {
      const eventFile = await this.eventFilesService.create(createEventFileDto);
      return res.status(HttpStatus.OK).json({ statusCode: HttpStatus.OK, id: eventFile, message: "Event File Created Successfully" });
    } catch (error) {
      throw new HttpException(error.message, HttpStatus.BAD_REQUEST);
    }
  }

  @Get()
  @ApiBearerAuth('access-token')
  async findAll(@Res() res) {
    try {
      const eventFiles = await this.eventFilesService.findAll();
      return res.status(HttpStatus.OK).json({ statusCode: HttpStatus.OK, data: eventFiles });
    } catch (error) {
      throw new HttpException(error.message, HttpStatus.BAD_REQUEST);
    }
  }

  @Get(':id')
  @ApiBearerAuth('access-token')
  async findOne(@Param('id') id: string, @Res() res) {
    try {
      const eventFile = await this.eventFilesService.findOne(+id);
      return res.status(HttpStatus.OK).json({ statusCode: HttpStatus.OK, data: eventFile });
    } catch (error) {
      throw new HttpException(error.message, HttpStatus.BAD_REQUEST);
    }
  }

  @Patch(':id')
  @ApiBearerAuth('access-token')
  async update(@Param('id') id: string, @Body() updateEventFileDto: UpdateEventFileDto, @Res() res) {
    try {
      const eventFile = await this.eventFilesService.update(+id, updateEventFileDto);
      return res.status(HttpStatus.OK).json({ statusCode: HttpStatus.OK, id: eventFile, message: "Event File Updated Successfully"  });
    } catch (error) {
      throw new HttpException(error.message, HttpStatus.BAD_REQUEST);
    }
  }

  @Delete(':id')
  @ApiBearerAuth('access-token')
  async remove(@Param('id') id: string, @Res() res) {
    try {
      const eventFile = await this.eventFilesService.remove(+id);
      return res.status(HttpStatus.OK).json({ statusCode: HttpStatus.OK, id: eventFile, message: "Event File Removed Successfully" });
    } catch (error) {
      throw new HttpException(error.message, HttpStatus.BAD_REQUEST);
    }
  }
}