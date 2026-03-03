import { Controller, Get, Post, Body, Patch, Param, Delete, HttpException, HttpStatus, Res } from '@nestjs/common';
import { PlanningsService } from './plannings.service';
import { CreatePlanningDto } from './dto/create-planning.dto';
import { UpdatePlanningDto } from './dto/update-planning.dto';
import { ApiBearerAuth, ApiTags } from '@nestjs/swagger';
@ApiTags('plannings')

@Controller('plannings')
export class PlanningsController {
  constructor(private readonly planningsService: PlanningsService) { }

  @Post()
  @ApiBearerAuth('access-token')
  async create(@Body() createPlanningDto: CreatePlanningDto, @Res() res) {
    try {
      const planning = await this.planningsService.create(createPlanningDto);
      return res.status(HttpStatus.OK).json({ statusCode: HttpStatus.OK, id: planning, message: "Planning Created Successfully" });
    } catch (error) {
      throw new HttpException(error.message, HttpStatus.BAD_REQUEST);
    }
  }

  @Get()
  @ApiBearerAuth('access-token')
  async findAll(@Res() res) {
    try {
      const plannings = await this.planningsService.findAll();
      return res.status(HttpStatus.OK).json({ statusCode: HttpStatus.OK, data: plannings });
    } catch (error) {
      throw new HttpException(error.message, HttpStatus.BAD_REQUEST);
    }
  }

  @Get(':id')
  @ApiBearerAuth('access-token')
  async findOne(@Param('id') id: string, @Res() res) {
    try {
      const planning = await this.planningsService.findOne(+id);
      return res.status(HttpStatus.OK).json({ statusCode: HttpStatus.OK, data: planning });
    } catch (error) {
      throw new HttpException(error.message, HttpStatus.BAD_REQUEST);
    }
  }

  @Patch(':id')
  @ApiBearerAuth('access-token')
  async update(@Param('id') id: string, @Body() updatePlanningDto: UpdatePlanningDto, @Res() res) {
    try {
      const planning = await this.planningsService.update(+id, updatePlanningDto);
      return res.status(HttpStatus.OK).json({ statusCode: HttpStatus.OK, id: planning, message: "Planning Updated Successfully" });
    } catch (error) {
      throw new HttpException(error.message, HttpStatus.BAD_REQUEST);
    }
  }

  @Delete(':id')
  @ApiBearerAuth('access-token')
  async remove(@Param('id') id: string, @Res() res) {
    try {
      const planning = await this.planningsService.remove(+id);
      return res.status(HttpStatus.OK).json({ statusCode: HttpStatus.OK, id: planning, message: "Planning Deleted Successfully" });
    } catch (error) {
      throw new HttpException(error.message, HttpStatus.BAD_REQUEST);
    }
  }
}