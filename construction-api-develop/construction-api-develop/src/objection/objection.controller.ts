import { Controller, Get, Post, Body, Patch, Param, Delete, ParseIntPipe, HttpException, HttpStatus, Query } from '@nestjs/common';
import { ObjectionService } from './objection.service';
import { CreateObjectionDto } from './dto/create-objection.dto';
import { UpdateObjectionDto } from './dto/update-objection.dto';
import { ApiTags, ApiOperation, ApiParam, ApiQuery, ApiResponse } from '@nestjs/swagger';

@ApiTags('objection')
@Controller('objection')
export class ObjectionController {
  constructor(private readonly objectionService: ObjectionService) {}

  @Post()
  @ApiOperation({ summary: 'Create a new objection' })
  @ApiResponse({ status: 201, description: 'Objection created successfully' })
  @ApiResponse({ status: 400, description: 'Bad request' })
  @ApiResponse({ status: 404, description: 'Reserve not found' })
  async create(@Body() createObjectionDto: CreateObjectionDto) {
    try {
      return await this.objectionService.create(createObjectionDto);
    } catch (error) {
      if (error.status === HttpStatus.NOT_FOUND) {
        throw error;
      }
      throw new HttpException(
        {
          status: HttpStatus.INTERNAL_SERVER_ERROR,
          error: 'Error creating objection',
          message: error.message,
        },
        HttpStatus.INTERNAL_SERVER_ERROR,
      );
    }
  }

  @Get()
  @ApiOperation({ summary: 'Get all objections or filter by PV' })
  @ApiQuery({ name: 'pvId', required: false, type: Number })
  @ApiResponse({ status: 200, description: 'Objections retrieved successfully' })
  async findAll(@Query('pvId') pvId?: string) {
    try {
      if (pvId) {
        return await this.objectionService.findByPV(Number(pvId));
      }
      return await this.objectionService.findAll();
    } catch (error) {
      throw new HttpException(
        {
          status: HttpStatus.INTERNAL_SERVER_ERROR,
          error: 'Error retrieving objections',
          message: error.message,
        },
        HttpStatus.INTERNAL_SERVER_ERROR,
      );
    }
  }

  @Get(':id')
  @ApiOperation({ summary: 'Get an objection by id' })
  @ApiParam({ name: 'id', type: 'number' })
  @ApiResponse({ status: 200, description: 'Objection retrieved successfully' })
  @ApiResponse({ status: 404, description: 'Objection not found' })
  async findOne(@Param('id', ParseIntPipe) id: number) {
    try {
      return await this.objectionService.findOne(id);
    } catch (error) {
      if (error.status === HttpStatus.NOT_FOUND) {
        throw error;
      }
      throw new HttpException(
        {
          status: HttpStatus.INTERNAL_SERVER_ERROR,
          error: 'Error retrieving objection',
          message: error.message,
        },
        HttpStatus.INTERNAL_SERVER_ERROR,
      );
    }
  }

  @Patch(':id')
  @ApiOperation({ summary: 'Update an objection' })
  @ApiParam({ name: 'id', type: 'number' })
  @ApiResponse({ status: 200, description: 'Objection updated successfully' })
  @ApiResponse({ status: 404, description: 'Objection not found' })
  async update(@Param('id', ParseIntPipe) id: number, @Body() updateObjectionDto: UpdateObjectionDto) {
    try {
      return await this.objectionService.update(id, updateObjectionDto);
    } catch (error) {
      if (error.status === HttpStatus.NOT_FOUND) {
        throw error;
      }
      throw new HttpException(
        {
          status: HttpStatus.INTERNAL_SERVER_ERROR,
          error: 'Error updating objection',
          message: error.message,
        },
        HttpStatus.INTERNAL_SERVER_ERROR,
      );
    }
  }

  @Delete(':id')
  @ApiOperation({ summary: 'Delete an objection' })
  @ApiParam({ name: 'id', type: 'number' })
  @ApiResponse({ status: 200, description: 'Objection deleted successfully' })
  @ApiResponse({ status: 404, description: 'Objection not found' })
  async remove(@Param('id', ParseIntPipe) id: number) {
    try {
      return await this.objectionService.remove(id);
    } catch (error) {
      if (error.status === HttpStatus.NOT_FOUND) {
        throw error;
      }
      throw new HttpException(
        {
          status: HttpStatus.INTERNAL_SERVER_ERROR,
          error: 'Error deleting objection',
          message: error.message,
        },
        HttpStatus.INTERNAL_SERVER_ERROR,
      );
    }
  }
}
