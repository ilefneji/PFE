import { Controller, Get, Post, Body, Param, Patch, Delete } from '@nestjs/common';
import { CreateTaskDto } from './dto/create-task.dto';
import { UpdateTaskDto } from './dto/update-task.dto';
import { TasksService } from './tasks.service';
import { Task } from './entities/task.entity';
import { ApiBearerAuth, ApiTags } from '@nestjs/swagger';
@ApiTags('tasks')
@Controller('tasks')
export class TasksController {
  constructor(private readonly taskService: TasksService) {}

  @Post()
  @ApiBearerAuth('access-token')

  create(@Body() createTaskDto: CreateTaskDto){
    return this.taskService.create(createTaskDto);
  }

  @Get()
  @ApiBearerAuth('access-token')

  findAll() {
    return this.taskService.findAll();
  }

  @Get(':id')
  @ApiBearerAuth('access-token')

  findOne(@Param('id') id: string){
    return this.taskService.findOne(+id);
  }

  @Patch(':id')
  @ApiBearerAuth('access-token')

  update(@Param('id') id: string, @Body() updateTaskDto: UpdateTaskDto){
    return this.taskService.update(+id, updateTaskDto);
  }

  @Delete(':id')
  @ApiBearerAuth('access-token')

  remove(@Param('id') id: string){
    return this.taskService.remove(+id);
  }
}
