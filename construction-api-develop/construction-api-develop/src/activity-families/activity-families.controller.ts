import { Controller, Get, Post, Body, Patch, Param, Delete, HttpException, HttpStatus, Res } from '@nestjs/common';
import { ActivityFamiliesService } from './activity-families.service';
import { CreateActivityFamilyDto } from './dto/create-activity-family.dto';
import { UpdateActivityFamilyDto } from './dto/update-activity-family.dto';
import { ApiBearerAuth, ApiTags } from '@nestjs/swagger';
@ApiTags('activity-families')
@Controller('activity-families')
export class ActivityFamiliesController {
  constructor(private readonly activityFamiliesService: ActivityFamiliesService) {}

  @Post()
  @ApiBearerAuth('access-token')
  async create(@Body() createActivityFamilyDto: CreateActivityFamilyDto, @Res() res) {
    try {
      const result = await this.activityFamiliesService.create(createActivityFamilyDto);
      return res.status(HttpStatus.OK).json({ statusCode: HttpStatus.OK, id: result, message: "Activity Family Created Successfully" });
    } catch (error) {
      throw new HttpException(error.message, HttpStatus.BAD_REQUEST);
    }
  }

  @Get()
  @ApiBearerAuth('access-token')
  async findAll(@Res() res) {
    try {
      const activities = await this.activityFamiliesService.findAll();
      return res.status(HttpStatus.OK).json({ statusCode: HttpStatus.OK, data: activities });
    } catch (error) {
      throw new HttpException(error.message, HttpStatus.BAD_REQUEST);
    }
  }

  @Get(':id')
  @ApiBearerAuth('access-token')
  async findOne(@Param('id') id: string, @Res() res) {
    try {
      const activityFamilies = await this.activityFamiliesService.findOne(+id);
      return res.status(HttpStatus.OK).json({ statusCode: HttpStatus.OK, data: activityFamilies });
    } catch (error) {
      throw new HttpException(error.message, HttpStatus.BAD_REQUEST);
    }
  }

  @Patch(':id')
  @ApiBearerAuth('access-token')
  async update(@Param('id') id: string, @Body() updateActivityFamilyDto: UpdateActivityFamilyDto, @Res() res) {
    try {
      const activityFamily = await this.activityFamiliesService.update(+id, updateActivityFamilyDto);
      return res.status(HttpStatus.OK).json({ statusCode: HttpStatus.OK, data: activityFamily, message: "Activity Family Updated Successfully"});
    } catch (error) {
      throw new HttpException(error.message, HttpStatus.BAD_REQUEST);
    }
  }

  @Delete(':id')
  @ApiBearerAuth('access-token')
  async remove(@Param('id') id: string, @Res() res) {
    try {
      const activityFamily = await this.activityFamiliesService.remove(+id);
      return res.status(HttpStatus.OK).json({ statusCode: HttpStatus.OK, data: activityFamily, message: "Activity Family Deleted Successfully"});
    } catch (error) {
      throw new HttpException(error.message, HttpStatus.BAD_REQUEST);
    }
  }
}