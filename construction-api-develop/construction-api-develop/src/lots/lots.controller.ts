import { Controller, Get, Post, Body, Patch, Param, Delete } from '@nestjs/common';
import { ApiTags, ApiOperation, ApiResponse } from '@nestjs/swagger';
import { LotsService } from './lots.service';
import { CreateLotDto } from './dto/create-lot.dto';
import { UpdateLotDto } from './dto/update-lot.dto';
import { AffectTaskDto } from './dto/affect-task.dto';
import { AffectTasksDto } from './dto/affect-tasks.dto';

@ApiTags('lots')
@Controller('lots')
export class LotsController {
  constructor(private readonly lotsService: LotsService) {}

  @Post()
  @ApiOperation({ summary: 'Create a new lot' })
  @ApiResponse({ status: 200, description: 'Lot created successfully' })
  create(@Body() createLotDto: CreateLotDto) {
    return this.lotsService.create(createLotDto);
  }

  @Get()
  @ApiOperation({ summary: 'Get all lots' })
  @ApiResponse({ status: 200, description: 'List of all lots' })
  findAll() {
    return this.lotsService.findAll();
  }

  @Get('project/:projectId')
  @ApiOperation({ summary: 'Get all lots for a specific project' })
  @ApiResponse({ status: 200, description: 'List of lots for the project' })
  findByProject(@Param('projectId') projectId: string) {
    return this.lotsService.findByProject(+projectId);
  }

  @Get(':id')
  @ApiOperation({ summary: 'Get a lot by ID' })
  @ApiResponse({ status: 200, description: 'Lot found' })
  @ApiResponse({ status: 404, description: 'Lot not found' })
  findOne(@Param('id') id: string) {
    return this.lotsService.findOne(+id);
  }

  @Patch(':id')
  @ApiOperation({ summary: 'Update a lot' })
  @ApiResponse({ status: 200, description: 'Lot updated successfully' })
  update(@Param('id') id: string, @Body() updateLotDto: UpdateLotDto) {
    return this.lotsService.update(+id, updateLotDto);
  }

  @Delete(':id')
  @ApiOperation({ summary: 'Delete a lot' })
  @ApiResponse({ status: 200, description: 'Lot deleted successfully' })
  remove(@Param('id') id: string) {
    return this.lotsService.remove(+id);
  }

  @Post(':id/affect-task')
  @ApiOperation({ summary: 'Affect a task to a lot' })
  @ApiResponse({ status: 200, description: 'Task affected to lot successfully' })
  @ApiResponse({ status: 404, description: 'Lot or task not found' })
  affectTaskToLot(@Param('id') id: string, @Body() affectTaskDto: AffectTaskDto) {
    return this.lotsService.affectTaskToLot(+id, affectTaskDto);
  }

  @Post(':id/affect-tasks')
  @ApiOperation({ summary: 'Affect multiple tasks to a lot' })
  @ApiResponse({ status: 200, description: 'Tasks affected to lot successfully' })
  @ApiResponse({ status: 404, description: 'Lot or some tasks not found' })
  affectTasksToLot(@Param('id') id: string, @Body() affectTasksDto: AffectTasksDto) {
    return this.lotsService.affectTasksToLot(+id, affectTasksDto);
  }

  @Get(':id/tasks')
  @ApiOperation({ summary: 'Get all tasks for a specific lot' })
  @ApiResponse({ status: 200, description: 'List of tasks for the lot' })
  @ApiResponse({ status: 404, description: 'Lot not found' })
  findTasksByLotId(@Param('id') id: string) {
    return this.lotsService.findTasksByLotId(+id);
  }
}
