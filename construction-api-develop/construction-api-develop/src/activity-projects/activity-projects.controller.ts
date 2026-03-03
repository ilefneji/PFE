import { Controller, Get, Post, Body, Patch, Param, Delete, Res, HttpStatus, HttpException } from '@nestjs/common';
import { ActivityProjectsService } from './activity-projects.service';
import { CreateActivityProjectDto } from './dto/create-activity-project.dto';
import { UpdateActivityProjectDto } from './dto/update-activity-project.dto';
import { ApiBearerAuth, ApiTags } from '@nestjs/swagger';

@ApiTags('activity-projects')
@Controller('activity-projects')
export class ActivityProjectsController {
  constructor(private readonly activityProjectsService: ActivityProjectsService) {}

  @Post()
  @ApiBearerAuth('access-token')
  async create(@Body() createActivityProjectDto: CreateActivityProjectDto, @Res() res) {
    try {
      const result = await this.activityProjectsService.create(createActivityProjectDto);
      return res.status(HttpStatus.OK).json({ statusCode: HttpStatus.OK, id: result, message: "Activity Project Created Successfully" });
    } catch (error) {
      throw new HttpException(error.message, HttpStatus.BAD_REQUEST);
    }
  }

  @Get()
  @ApiBearerAuth('access-token')
  async findAll(@Res() res) {
    try {
      const activityProjects = await this.activityProjectsService.findAll();
      return res.status(HttpStatus.OK).json({ statusCode: HttpStatus.OK, data: activityProjects});
    } catch (error) {
      throw new HttpException(error.message, HttpStatus.BAD_REQUEST);
    }
  }

  @Get(':id')
  @ApiBearerAuth('access-token')
  async findOne(@Param('id') id: string, @Res() res) {
    try {
      const activityProject = await this.activityProjectsService.findOne(+id);
      return res.status(HttpStatus.OK).json({ statusCode: HttpStatus.OK, data: activityProject});
    } catch (error) {
      throw new HttpException(error.message, HttpStatus.BAD_REQUEST);
    }
  }

  @Patch(':id')
  @ApiBearerAuth('access-token')
  async update(@Param('id') id: string, @Body() updateActivityProjectDto: UpdateActivityProjectDto, @Res() res) {
    try {
      const activityProject = await this.activityProjectsService.update(+id, updateActivityProjectDto);
      return res.status(HttpStatus.OK).json({ statusCode: HttpStatus.OK, id: activityProject, message: "Activity Project Updated Successfully"});
    } catch (error) {
      throw new HttpException(error.message, HttpStatus.BAD_REQUEST);
    }
  }

  @Delete(':id')
  @ApiBearerAuth('access-token')
  async remove(@Param('id') id: string, @Res() res) {
    try {
      const activityProject = await this.activityProjectsService.remove(+id);
      return res.status(HttpStatus.OK).json({ statusCode: HttpStatus.OK, id: activityProject, message: "Activity Project Deleted Successfully"});
    } catch (error) {
      throw new HttpException(error.message, HttpStatus.BAD_REQUEST);
    }
  }
}
