import { Controller, Get, Post, Body, Patch, Param, Delete, HttpException, HttpStatus, Res } from '@nestjs/common';
import { EventSectionsService } from './event-sections.service';
import { CreateEventSectionDto } from './dto/create-event-section.dto';
import { UpdateEventSectionDto } from './dto/update-event-section.dto';
import { ApiBearerAuth, ApiTags } from '@nestjs/swagger';
@ApiTags('event-sections')
@Controller('event-sections')
export class EventSectionsController {
  constructor(private readonly eventSectionsService: EventSectionsService) {}

  @Post()
  @ApiBearerAuth('access-token')
  async create(@Body() createEventSectionDto: CreateEventSectionDto, @Res() res) {
    try {
      const eventSection = await this.eventSectionsService.create(createEventSectionDto);
      return res.status(HttpStatus.OK).json({ statusCode: HttpStatus.OK, id: eventSection, message: "Event Item Created Successfully" });
    } catch (error) {
      throw new HttpException(error.message, HttpStatus.BAD_REQUEST);
    }
  }

  @Get()
  @ApiBearerAuth('access-token')
  async findAll( @Res() res) {
    try {
      const eventSections = await this.eventSectionsService.findAll();
      return res.status(HttpStatus.OK).json({ statusCode: HttpStatus.OK, data: eventSections });
    } catch (error) {
      throw new HttpException(error.message, HttpStatus.BAD_REQUEST);
    }
  }

  @Get(':id')
  @ApiBearerAuth('access-token')
  async findOne(@Param('id') id: string, @Res() res) {
    try {
      const eventSection = await this.eventSectionsService.findOne(+id);
      return res.status(HttpStatus.OK).json({ statusCode: HttpStatus.OK, data: eventSection });

    } catch (error) {
      throw new HttpException(error.message, HttpStatus.BAD_REQUEST);
    }
  }

  @Patch(':id')
  @ApiBearerAuth('access-token')
  async update(@Param('id') id: string, @Body() updateEventSectionDto: UpdateEventSectionDto, @Res() res) {
    try {
      const eventSection = await this.eventSectionsService.update(+id, updateEventSectionDto);
      return res.status(HttpStatus.OK).json({ statusCode: HttpStatus.OK, id: eventSection, message: "Event Item Updated Successfully" });
    } catch (error) {
      throw new HttpException(error.message, HttpStatus.BAD_REQUEST);
    }
  }

  @Delete(':id')
  @ApiBearerAuth('access-token')
  async remove(@Param('id') id: string, @Res() res) {
    try {
      const eventSection = await this.eventSectionsService.remove(+id);
      return res.status(HttpStatus.OK).json({ statusCode: HttpStatus.OK, id: eventSection, message: "Event Item Deleted Successfully" });
    } catch (error) {
      throw new HttpException(error.message, HttpStatus.BAD_REQUEST);
    }
  }
}