import { Controller, Get, Post, Body, Patch, Param, Delete, HttpException, HttpStatus, Res } from '@nestjs/common';
import { ActivitiesService } from './activities.service';
import { CreateActivityDto } from './dto/create-activity.dto';
import { UpdateActivityDto } from './dto/update-activity.dto';
import { ApiBearerAuth, ApiTags } from '@nestjs/swagger';
@ApiTags('activities')
@Controller('activities')
export class ActivitiesController {
  constructor(private readonly activitiesService: ActivitiesService) { }

  @Post()
  @ApiBearerAuth('access-token')
  async create(@Body() createActivityDto: CreateActivityDto, @Res() res) {
    try {
      const result = await this.activitiesService.create(createActivityDto);
      return res.status(HttpStatus.CREATED).json({
        statusCode: HttpStatus.CREATED,
        message: 'Activity Created Successfully',
        data: result, // Returning the created activity data
      });
    } catch (error) {
      throw new HttpException(
        error.message || 'Failed to create activity',
        HttpStatus.BAD_REQUEST,
      );
    }
  }

  @Get()
  @ApiBearerAuth('access-token')
  async findAll(@Res() res) {
    try {
      const activities = await this.activitiesService.findAll();
      return res.status(HttpStatus.OK).json({
        statusCode: HttpStatus.OK,
        data: activities,
      });
    } catch (error) {
      throw new HttpException(
        error.message || 'Failed to fetch activities',
        HttpStatus.INTERNAL_SERVER_ERROR,
      );
    }
  }

  @Get(':id')
  @ApiBearerAuth('access-token')
  async findOne(@Param('id') id: string, @Res() res) {
    try {
      const activity = await this.activitiesService.findOne(+id);
      if (!activity) {
        throw new HttpException(
          'Activity not found',
          HttpStatus.NOT_FOUND,
        );
      }
      return res.status(HttpStatus.OK).json({
        statusCode: HttpStatus.OK,
        data: activity,
      });
    } catch (error) {
      throw new HttpException(
        error.message || 'Failed to fetch activity',
        HttpStatus.BAD_REQUEST,
      );
    }
  }
  // Fetch activities by projectId
  @Get('project/:projectId')
  @ApiBearerAuth('access-token')
  async getActivitiesByProjectId(@Param('projectId') projectId: number) {
    try {
      const numericProjectId = Number(projectId);
      const activities = await this.activitiesService.findByProjectId(numericProjectId);

      // Return the activities or an empty array if no activities are found
      return activities;
    } catch (error) {
      throw new HttpException('Failed to fetch activities', HttpStatus.BAD_REQUEST);
    }
  }
  @Patch(':id')
  @ApiBearerAuth('access-token')
  async update(@Param('id') id: string, @Body() updateActivityDto: UpdateActivityDto, @Res() res) {
    try {
      const updatedActivity = await this.activitiesService.update(+id, updateActivityDto);
      if (!updatedActivity) {
        throw new HttpException(
          'Activity not found for update',
          HttpStatus.NOT_FOUND,
        );
      }
      return res.status(HttpStatus.OK).json({
        statusCode: HttpStatus.OK,
        message: 'Activity Updated Successfully',
        data: updatedActivity,
      });
    } catch (error) {
      throw new HttpException(
        error.message || `Failed to update activity ${error.message}`,
        HttpStatus.BAD_REQUEST,
      );
    }
  }

  @Delete(':id')
  @ApiBearerAuth('access-token')
  async remove(@Param('id') id: string, @Res() res) {
    try {
      const deletedActivity = await this.activitiesService.remove(+id);
      if (!deletedActivity) {
        throw new HttpException(
          'Activity not found for deletion',
          HttpStatus.NOT_FOUND,
        );
      }
      return res.status(HttpStatus.OK).json({
        statusCode: HttpStatus.OK,
        message: 'Activity Deleted Successfully',
        data: deletedActivity,
      });
    } catch (error) {
      throw new HttpException(
        error.message || 'Failed to delete activity',
        HttpStatus.BAD_REQUEST,
      );
    }
  }
}
