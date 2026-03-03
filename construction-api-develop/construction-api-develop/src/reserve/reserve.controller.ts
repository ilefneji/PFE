import { Controller, Get, Post, Body, Patch, Param, Delete, ParseIntPipe, Query, HttpException, HttpStatus } from '@nestjs/common';
import { ReserveService } from './reserve.service';
import { CreateReserveDto } from './dto/create-reserve.dto';
import { UpdateReserveDto } from './dto/update-reserve.dto';
import { CreateObjectionDto } from './dto/create-objection.dto';
import { ApiTags, ApiOperation, ApiParam, ApiQuery } from '@nestjs/swagger';

@ApiTags('reserve')
@Controller('reserve')
export class ReserveController {
  constructor(private readonly reserveService: ReserveService) {}

  @Post()
  @ApiOperation({ summary: 'Create a new reserve' })
  async create(@Body() createReserveDto: CreateReserveDto) {
    try {
      return await this.reserveService.create(createReserveDto);
    } catch (error) {
      throw new HttpException(
        {
          status: HttpStatus.INTERNAL_SERVER_ERROR,
          error: 'Error creating reserve',
          message: error.message,
        },
        HttpStatus.INTERNAL_SERVER_ERROR,
      );
    }
  }

  @Get()
  @ApiOperation({ summary: 'Get all reserves or filter by project' })
  @ApiQuery({ name: 'projectId', required: false, type: Number })
  async findAll(@Query('projectId') projectId?: string) {
    try {
      if (projectId) {
        return await this.reserveService.findByProject(Number(projectId));
      }
      return await this.reserveService.findAll();
    } catch (error) {
      throw new HttpException(
        {
          status: HttpStatus.INTERNAL_SERVER_ERROR,
          error: 'Error retrieving reserves',
          message: error.message,
        },
        HttpStatus.INTERNAL_SERVER_ERROR,
      );
    }
  }

  @Get(':id')
  @ApiOperation({ summary: 'Get a reserve by id' })
  @ApiParam({ name: 'id', type: 'number' })
  async findOne(@Param('id', ParseIntPipe) id: number) {
    try {
      const reserve = await this.reserveService.findOne(id);
      if (!reserve) {
        throw new HttpException(
          {
            status: HttpStatus.NOT_FOUND,
            error: 'Reserve not found',
          },
          HttpStatus.NOT_FOUND,
        );
      }
      return reserve;
    } catch (error) {
      if (error instanceof HttpException) {
        throw error;
      }
      throw new HttpException(
        {
          status: HttpStatus.INTERNAL_SERVER_ERROR,
          error: 'Error retrieving reserve',
          message: error.message,
        },
        HttpStatus.INTERNAL_SERVER_ERROR,
      );
    }
  }

  @Patch(':id')
  @ApiOperation({ summary: 'Update a reserve' })
  @ApiParam({ name: 'id', type: 'number' })
  async update(@Param('id', ParseIntPipe) id: number, @Body() updateReserveDto: UpdateReserveDto) {
    try {
      const reserve = await this.reserveService.update(id, updateReserveDto);
      if (!reserve) {
        throw new HttpException(
          {
            status: HttpStatus.NOT_FOUND,
            error: 'Reserve not found',
          },
          HttpStatus.NOT_FOUND,
        );
      }
      return reserve;
    } catch (error) {
      if (error instanceof HttpException) {
        throw error;
      }
      throw new HttpException(
        {
          status: HttpStatus.INTERNAL_SERVER_ERROR,
          error: 'Error updating reserve',
          message: error.message,
        },
        HttpStatus.INTERNAL_SERVER_ERROR,
      );
    }
  }

  @Delete(':id')
  @ApiOperation({ summary: 'Delete a reserve' })
  @ApiParam({ name: 'id', type: 'number' })
  async remove(@Param('id', ParseIntPipe) id: number) {
    try {
      const reserve = await this.reserveService.remove(id);
      if (!reserve) {
        throw new HttpException(
          {
            status: HttpStatus.NOT_FOUND,
            error: 'Reserve not found',
          },
          HttpStatus.NOT_FOUND,
        );
      }
      return reserve;
    } catch (error) {
      if (error instanceof HttpException) {
        throw error;
      }
      throw new HttpException(
        {
          status: HttpStatus.INTERNAL_SERVER_ERROR,
          error: 'Error deleting reserve',
          message: error.message,
        },
        HttpStatus.INTERNAL_SERVER_ERROR,
      );
    }
  }

  @Post('objection')
  @ApiOperation({ summary: 'Add an objection to a PV' })
  async addObjection(@Body() createObjectionDto: CreateObjectionDto) {
    try {
      return await this.reserveService.addObjection(createObjectionDto);
    } catch (error) {
      throw new HttpException(
        {
          status: HttpStatus.INTERNAL_SERVER_ERROR,
          error: 'Error adding objection',
          message: error.message,
        },
        HttpStatus.INTERNAL_SERVER_ERROR,
      );
    }
  }

  @Get('objections/:pvId')
  @ApiOperation({ summary: 'Get all objections for a PV' })
  @ApiParam({ name: 'pvId', type: 'number' })
  async getObjectionsByPV(@Param('pvId', ParseIntPipe) pvId: number) {
    try {
      return await this.reserveService.getObjectionsByPV(pvId);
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

  @Get('gallery/:projectId')
  @ApiOperation({ summary: 'Get all documents in reserves by project ID for gallery use' })
  @ApiParam({ name: 'projectId', type: 'number' })
  async getGalleryByProject(@Param('projectId', ParseIntPipe) projectId: number) {
    try {
      return await this.reserveService.getDocumentsByProjectId(projectId);
    } catch (error) {
      throw new HttpException(
        {
          status: HttpStatus.INTERNAL_SERVER_ERROR,
          error: 'Error retrieving gallery documents',
          message: error.message,
        },
        HttpStatus.INTERNAL_SERVER_ERROR,
      );
    }
  }

  @Get('gallery-with-children/:parentProjectId')
  @ApiOperation({ summary: 'Get all documents in reserves by parent project ID and all its child projects for gallery use' })
  @ApiParam({ name: 'parentProjectId', type: 'number' })
  async getGalleryByParentProject(@Param('parentProjectId', ParseIntPipe) parentProjectId: number) {
    try {
      return await this.reserveService.getDocumentsByParentProjectId(parentProjectId);
    } catch (error) {
      throw new HttpException(
        {
          status: HttpStatus.INTERNAL_SERVER_ERROR,
          error: 'Error retrieving gallery documents from parent and child projects',
          message: error.message,
        },
        HttpStatus.INTERNAL_SERVER_ERROR,
      );
    }
  }
}
