import { Controller, Get, Post, Body, Patch, Param, Delete, HttpException, HttpStatus, Res, Query } from '@nestjs/common';
import { UserProjectsService } from './user-projects.service';
import { CreateUserProjectDto } from './dto/create-user-project.dto';
import { UpdateUserProjectDto } from './dto/update-user-project.dto';
import { CreateUserProjectsDto } from './dto/create-user-projects.dto';
import { ApiBearerAuth, ApiTags } from '@nestjs/swagger';
@ApiTags('user-projects')
@Controller('user-project-s')
export class UserProjectsController {
  constructor(private readonly userProjectsService: UserProjectsService) {}

  @Post()
  @ApiBearerAuth('access-token')
  async create(@Body() createUserProjectDto: CreateUserProjectDto, @Res() res) {
    try {
      const userProject = await this.userProjectsService.create(createUserProjectDto);
      return res.status(HttpStatus.OK).json({ statusCode: HttpStatus.OK, id: userProject, message: "User Project s Created Successfully" });
    } catch (error) {
      throw new HttpException(error.message, HttpStatus.BAD_REQUEST);
    }
  }

  @Post("create-many")
  @ApiBearerAuth('access-token')
  async createMany(@Body() CreateUserProjectsDto: CreateUserProjectsDto, @Res() res) {
    try {
      const userProjects = await this.userProjectsService.createMany(CreateUserProjectsDto);
      return res.status(HttpStatus.OK).json({ statusCode: HttpStatus.OK, message: "User Project s Created Successfully" });
    } catch (error) {
      throw new HttpException(error.message, HttpStatus.BAD_REQUEST);
    }
  }

  @Get()
  @ApiBearerAuth('access-token')
  async findAll(@Res() res) {
    try {
      const userProjects = await this.userProjectsService.findAll();
      return res.status(HttpStatus.OK).json({ statusCode: HttpStatus.OK, data: userProjects });
    } catch (error) {
      throw new HttpException(error.message, HttpStatus.BAD_REQUEST);
    }
  }

  @Get(':id')
  @ApiBearerAuth('access-token')
  async findOne(@Param('id') id: string, @Res() res) {
    try {
      const userProject = await this.userProjectsService.findOne(+id);
      return res.status(HttpStatus.OK).json({ statusCode: HttpStatus.OK, data: userProject });
    } catch (error) {
      throw new HttpException(error.message, HttpStatus.BAD_REQUEST);
    }
  }

  @Patch('accept-invitation')
  @ApiBearerAuth('access-token')
  async acceptInvitation(@Query('userId') userId: string, @Query('projectId') projectId: string, @Res() res) {
    try {
      const result = await this.userProjectsService.acceptInvitation(+userId, +projectId);
      return res.status(HttpStatus.OK).json(result);
    } catch (error) {
      throw new HttpException(error.message, HttpStatus.BAD_REQUEST);
    }
  }

  @Patch('reject-invitation')
  @ApiBearerAuth('access-token')
  async rejectInvitation(@Query('userId') userId: string, @Query('projectId') projectId: string, @Res() res) {
    try {
      const result = await this.userProjectsService.rejectInvitation(+userId, +projectId);
      return res.status(HttpStatus.OK).json(result);
    } catch (error) {
      throw new HttpException(error.message, HttpStatus.BAD_REQUEST);
    }
  }

  @Patch(':id')
  @ApiBearerAuth('access-token')
  async update(@Param('id') id: string, @Body() updateUserProjectDto: UpdateUserProjectDto, @Res() res) {
    try {
      const userProject = await  this.userProjectsService.update(+id, updateUserProjectDto);
      return res.status(HttpStatus.OK).json({ statusCode: HttpStatus.OK, id: userProject, message: "User Project s Updated Successfully" });
    } catch (error) {
      throw new HttpException(error.message, HttpStatus.BAD_REQUEST);
    }
  }

  @Delete(':id')
  @ApiBearerAuth('access-token')
  async remove(@Param('id') id: string, @Res() res) {
    try {
      const userProject = await this.userProjectsService.remove(+id);
      return res.status(HttpStatus.OK).json({ statusCode: HttpStatus.OK, id: userProject, message: "User Project s Deleted Successfully"  });
    } catch (error) {
      throw new HttpException(error.message, HttpStatus.BAD_REQUEST);
    }
  }
}
