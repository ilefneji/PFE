import { Controller, Get, Post, Body, Patch, Param, Delete, HttpException, HttpStatus, Res } from '@nestjs/common';
import { EventUsersService } from './event-users.service';
import { CreateEventUserDto } from './dto/create-event-user.dto';
import { UpdateEventUserDto } from './dto/update-event-user.dto';
import { ApiBearerAuth, ApiTags } from '@nestjs/swagger';
@ApiTags('event-users')
@Controller('event-users')
export class EventUsersController {
  constructor(private readonly eventUsersService: EventUsersService) {}

  @Post()
  @ApiBearerAuth('access-token')
  async create(@Body() createEventUserDto: CreateEventUserDto, @Res() res) {
    try {
      const eventUser = await this.eventUsersService.create(createEventUserDto);
      return res.status(HttpStatus.OK).json({ statusCode: HttpStatus.OK, id: eventUser, message: "Event User Created Successfully" });
    } catch (error) {
      throw new HttpException(error.message, HttpStatus.BAD_REQUEST);
    }
  }

  @Get()
  @ApiBearerAuth('access-token')
  async findAll(@Res() res) {
    try {
      const eventUsers = await this.eventUsersService.findAll();
      return res.status(HttpStatus.OK).json({ statusCode: HttpStatus.OK, data: eventUsers});
    } catch (error) {
      throw new HttpException(error.message, HttpStatus.BAD_REQUEST);
    }
  }

  @Get(':id')
  @ApiBearerAuth('access-token')
  async findOne(@Param('id') id: string, @Res() res) {
    try {
      const eventUser = await this.eventUsersService.findOne(+id);
      return res.status(HttpStatus.OK).json({ statusCode: HttpStatus.OK, data: eventUser});
    } catch (error) {
      throw new HttpException(error.message, HttpStatus.BAD_REQUEST);
    }
  }

  @Patch(':id')
  @ApiBearerAuth('access-token')
  async update(@Param('id') id: string, @Body() updateEventUserDto: UpdateEventUserDto, @Res() res) {
    try {
      const eventUser = await this.eventUsersService.update(+id, updateEventUserDto);
      return res.status(HttpStatus.OK).json({ statusCode: HttpStatus.OK, id: eventUser, message: "Event User Updated Successfully" });
    } catch (error) {
      throw new HttpException(error.message, HttpStatus.BAD_REQUEST);
    }
  }

  @Delete(':id')
  @ApiBearerAuth('access-token')
  async remove(@Param('id') id: string, @Res() res) {
    try {
      await this.eventUsersService.remove(+id);
      return res.status(HttpStatus.OK).json({ statusCode: HttpStatus.OK, id, message: "Event User Deleted Successfully" });
    } catch (error) {
      throw new HttpException(error.message, HttpStatus.BAD_REQUEST);
    }
  }
}