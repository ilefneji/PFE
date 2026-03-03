import { Controller, Get, Post, Body, Patch, Param, Delete, HttpException, HttpStatus, Res } from '@nestjs/common';
import { EventItemsService } from './event-items.service';
import { CreateEventItemDto } from './dto/create-event-item.dto';
import { UpdateEventItemDto } from './dto/update-event-item.dto';
import { ApiBearerAuth, ApiTags } from '@nestjs/swagger';
@ApiTags('event-items')
@Controller('event-items')
export class EventItemsController {
  constructor(private readonly eventItemsService: EventItemsService) {}

  @Post()
  @ApiBearerAuth('access-token')
  async create(@Body() createEventItemDto: CreateEventItemDto, @Res() res) {
    try {
      const eventItem = await this.eventItemsService.create(createEventItemDto);
      return res.status(HttpStatus.OK).json({ statusCode: HttpStatus.OK, id: eventItem, message: "Event Item Created Successfully" });
    } catch (error) {
      throw new HttpException(error.message, HttpStatus.BAD_REQUEST);
    }
  }

  @Get()
  @ApiBearerAuth('access-token')
  async findAll( @Res() res) {
    try {
      const eventItems = await this.eventItemsService.findAll();
      return res.status(HttpStatus.OK).json({ statusCode: HttpStatus.OK, data: eventItems });
    } catch (error) {
      throw new HttpException(error.message, HttpStatus.BAD_REQUEST);
    }
  }

  @Get(':id')
  @ApiBearerAuth('access-token')
  async findOne(@Param('id') id: string, @Res() res) {
    try {
      const eventItem = await this.eventItemsService.findOne(+id);
      return res.status(HttpStatus.OK).json({ statusCode: HttpStatus.OK, data: eventItem });

    } catch (error) {
      throw new HttpException(error.message, HttpStatus.BAD_REQUEST);
    }
  }

  @Patch(':id')
  @ApiBearerAuth('access-token')
  async update(@Param('id') id: string, @Body() updateEventItemDto: UpdateEventItemDto, @Res() res) {
    try {
      const eventItem = await this.eventItemsService.update(+id, updateEventItemDto);
      return res.status(HttpStatus.OK).json({ statusCode: HttpStatus.OK, id: eventItem, message: "Event Item Updated Successfully" });
    } catch (error) {
      throw new HttpException(error.message, HttpStatus.BAD_REQUEST);
    }
  }

  @Delete(':id')
  @ApiBearerAuth('access-token')
  async remove(@Param('id') id: string, @Res() res) {
    try {
      const eventItem = await this.eventItemsService.remove(+id);
      return res.status(HttpStatus.OK).json({ statusCode: HttpStatus.OK, id: eventItem, message: "Event Item Deleted Successfully" });
    } catch (error) {
      throw new HttpException(error.message, HttpStatus.BAD_REQUEST);
    }
  }
}