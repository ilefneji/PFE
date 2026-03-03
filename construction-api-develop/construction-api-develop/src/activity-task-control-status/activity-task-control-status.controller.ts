import { Controller, Get, Post, Body, Param, Patch, Delete } from '@nestjs/common';
import { ActivityTaskControlStatusService } from './activity-task-control-status.service';
import { Prisma } from '@prisma/client';
import { CreateActivityTaskControlStatusDto } from './dto/create-activity-task-control-status.dto';
import { ApiTags } from '@nestjs/swagger';

@ApiTags('activity-task-control-status')
@Controller('activity-task-control-status')
export class ActivityTaskControlStatusController {
  constructor(private readonly service: ActivityTaskControlStatusService) {}

  // POST /activity-task-control-status
  @Post()
  create(@Body() data: CreateActivityTaskControlStatusDto) {
    return this.service.create(data);
  }

  // GET /activity-task-control-status
  @Get()
  findAll() {
    return this.service.findAll();
  }

  // GET /activity-task-control-status/:id
  @Get(':id')
  findOne(@Param('id') id: string) {
    return this.service.findOne(Number(id));
  }

  // PATCH /activity-task-control-status/:id
  @Patch(':id')
  update(@Param('id') id: string, @Body() data: CreateActivityTaskControlStatusDto) {
    return this.service.update(Number(id), data);
  }

  // DELETE /activity-task-control-status/:id
  @Delete(':id')
  remove(@Param('id') id: string) {
    return this.service.remove(Number(id));
  }
}
