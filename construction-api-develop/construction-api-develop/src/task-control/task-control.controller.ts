import { Controller, Get, Post, Body, Param, Patch, Delete } from '@nestjs/common';
import { CreateTaskControlDto } from './dto/create-task-control.dto';
import { UpdateTaskControlDto } from './dto/update-task-control.dto';
import { TaskControl } from './entities/task-control.entity';
import { TasksControlService } from './task-control.service';
import { ApiBearerAuth, ApiTags } from '@nestjs/swagger';
@ApiTags('task-controls')

@Controller('task-controls')
export class TaskControlController {
  constructor(private readonly taskControlService: TasksControlService) {}

  @Post()
  @ApiBearerAuth('access-token')

  create(@Body() createTaskControlDto: CreateTaskControlDto): Promise<TaskControl> {
    return this.taskControlService.create(createTaskControlDto);
  }

  @Get()
  @ApiBearerAuth('access-token')

  findAll() {
    return this.taskControlService.findAll();
  }

  @Get(':id')
  @ApiBearerAuth('access-token')

  findOne(@Param('id') id: string): Promise<TaskControl> {
    return this.taskControlService.findOne(+id);
  }

  @Patch(':id')
  @ApiBearerAuth('access-token')

  update(@Param('id') id: string, @Body() updateTaskControlDto: UpdateTaskControlDto): Promise<TaskControl> {
    return this.taskControlService.update(+id, updateTaskControlDto);
  }

  @Delete(':id')
  @ApiBearerAuth('access-token')

  remove(@Param('id') id: string) {
    return this.taskControlService.remove(+id);
  }
}
