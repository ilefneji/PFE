import { Controller, Get, Post, Body, Patch, Param, Delete, Query } from '@nestjs/common';
import { ApiTags, ApiOperation, ApiResponse, ApiParam, ApiQuery } from '@nestjs/swagger';
import { ZoneService } from './zone.service';
import { CreateZoneDto } from './dto/create-zone.dto';
import { UpdateZoneDto } from './dto/update-zone.dto';
import { Zone } from './entities/zone.entity';

@ApiTags('zones')
@Controller('zones')
export class ZoneController {
  constructor(private readonly zoneService: ZoneService) {}

  @Post()
  @ApiOperation({ summary: 'Create a new zone' })
  @ApiResponse({ status: 201, description: 'Zone successfully created.', type: Zone })
  @ApiResponse({ status: 400, description: 'Bad request.' })
  create(@Body() createZoneDto: CreateZoneDto) {
    return this.zoneService.create(createZoneDto);
  }

  @Get()
  @ApiOperation({ summary: 'Get all zones' })
  @ApiResponse({ status: 200, description: 'Return all zones.', type: [Zone] })
  @ApiQuery({ name: 'projectId', required: false, description: 'Filter zones by project ID' })
  findAll(@Query('projectId') projectId?: string) {
    if (projectId) {
      return this.zoneService.findByProject(+projectId);
    }
    return this.zoneService.findAll();
  }
  
  @Get('project/:id')
  @ApiOperation({ summary: 'Get zones by project ID' })
  @ApiResponse({ status: 200, description: 'Return zones for a specific project.', type: [Zone] })
  @ApiParam({ name: 'id', description: 'Project ID' })
  findByProject(@Param('id') id: string) {
    return this.zoneService.findByProject(+id);
  }

  @Get(':id')
  @ApiOperation({ summary: 'Get a zone by ID' })
  @ApiResponse({ status: 200, description: 'Return the zone.', type: Zone })
  @ApiResponse({ status: 404, description: 'Zone not found.' })
  @ApiParam({ name: 'id', description: 'Zone ID' })
  findOne(@Param('id') id: string) {
    return this.zoneService.findOne(+id);
  }

  @Patch(':id')
  @ApiOperation({ summary: 'Update a zone' })
  @ApiResponse({ status: 200, description: 'Zone successfully updated.', type: Zone })
  @ApiResponse({ status: 404, description: 'Zone not found.' })
  @ApiParam({ name: 'id', description: 'Zone ID' })
  update(@Param('id') id: string, @Body() updateZoneDto: UpdateZoneDto) {
    return this.zoneService.update(+id, updateZoneDto);
  }

  @Delete(':id')
  @ApiOperation({ summary: 'Delete a zone' })
  @ApiResponse({ status: 200, description: 'Zone successfully deleted.' })
  @ApiResponse({ status: 404, description: 'Zone not found.' })
  @ApiParam({ name: 'id', description: 'Zone ID' })
  remove(@Param('id') id: string) {
    return this.zoneService.remove(+id);
  }
}
