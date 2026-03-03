import { Controller, Get, Post, Body, Patch, Param, Delete } from '@nestjs/common';
import { ActivityUserService } from './activity-user.service';
import { CreateActivityUserDto } from './dto/create-activity-user.dto';
import { UpdateActivityUserDto } from './dto/update-activity-user.dto';
import { ApiTags } from '@nestjs/swagger';

@ApiTags('activity-user')
@Controller('activity-user')
export class ActivityUserController {
  constructor(private readonly activityUserService: ActivityUserService) {}

  @Post()
  create(@Body() createActivityUserDto: CreateActivityUserDto) {
    return this.activityUserService.create(createActivityUserDto);
  }

  @Get()
  findAll() {
    return this.activityUserService.findAll();
  }

  @Get(':id')
  findOne(@Param('id') id: string) {
    return this.activityUserService.findOne(+id);
  }

  @Patch(':id')
  update(@Param('id') id: string, @Body() updateActivityUserDto: UpdateActivityUserDto) {
    return this.activityUserService.update(+id, updateActivityUserDto);
  }

  @Delete(':id')
  remove(@Param('id') id: string) {
    return this.activityUserService.remove(+id);
  }
}
