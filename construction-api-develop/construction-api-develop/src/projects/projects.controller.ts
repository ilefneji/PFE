import { Controller, Get, Post, Body, Patch, Param, Delete, Req, HttpException, HttpStatus, Res, Query } from '@nestjs/common';
import { ProjectsService } from './projects.service';
import { CreateProjectDto } from './dto/create-project.dto';
import { UpdateProjectDto } from './dto/update-project.dto';
import { ApiBearerAuth, ApiParam, ApiTags } from '@nestjs/swagger';
@ApiTags('projects')
@Controller('projects')
export class ProjectsController {
  constructor(private readonly projectsService: ProjectsService) {}

  @Post()
  @ApiBearerAuth('access-token')
  async create(@Body() createProjectDto: CreateProjectDto, @Req() req, @Res() res) {
    try {
      const project = await this.projectsService.create(createProjectDto, req['userId']);
      return res.status(HttpStatus.OK).json({ statusCode: HttpStatus.OK, id: project, message: "Project Created Successfully" });
    } catch (error) {
      throw new HttpException(error.message, HttpStatus.BAD_REQUEST);
    }
  }

  @Get("")
  @ApiBearerAuth('access-token')
  async findAll(@Query('parentId') parentId: any, @Req() req, @Res() res) {
    try {
      const projects = await this.projectsService.findAll( req['userId'], +parentId);
      return res.status(HttpStatus.OK).json({ statusCode: HttpStatus.OK, data: projects });
    } catch (error) {
      throw new HttpException(error.message, HttpStatus.BAD_REQUEST);
    }
  }

  @Get(':id')
  @ApiBearerAuth('access-token')
  async findOne(@Param('id') id: string, @Res() res) {
    try {
      const project = await this.projectsService.findOne(+id);
      return res.status(HttpStatus.OK).json({ statusCode: HttpStatus.OK, data: project });
    } catch (error) {
      throw new HttpException(error.message, HttpStatus.BAD_REQUEST);
    }
  }

  @Patch(':id')
  @ApiBearerAuth('access-token')
  async update(@Param('id') id: string, @Body() updateProjectDto: UpdateProjectDto, @Req() req, @Res() res) {
    try {
      const project = await this.projectsService.update(+id, updateProjectDto);
      return res.status(HttpStatus.OK).json({ statusCode: HttpStatus.OK, data: project });
    } catch (error) {
      throw new HttpException(error.message, HttpStatus.BAD_REQUEST);
    }
  }
  @Patch('archiveProject/:id')
  @ApiBearerAuth('access-token')
  async archiveProject(@Param('id') id: string, @Req() req, @Res() res) {
    try {
      const project = await this.projectsService.archiveProject(+id);
      return res.status(HttpStatus.OK).json({ statusCode: HttpStatus.OK, id: project });
    } catch (error) {
      throw new HttpException(error.message, HttpStatus.BAD_REQUEST);
    }
  }

  @Delete(':id')
  @ApiBearerAuth('access-token')
  async remove(@Param('id') id: string, @Req() req, @Res() res) {
    try {
      const project = await this.projectsService.remove(+id);
      return res.status(HttpStatus.OK).json({ statusCode: HttpStatus.OK, id: project });
    } catch (error) {
      throw new HttpException(error.message, HttpStatus.BAD_REQUEST);
    }
  }

  @Patch('subproject/:id')
  @ApiBearerAuth('access-token')
  @ApiParam({ name: 'id', description: 'ID of the subproject to update' })
  async updateSubProject(@Param('id') id: string, @Body() updateProjectDto: UpdateProjectDto, @Req() req, @Res() res) {
    try {
      const subProject = await this.projectsService.updateSubProject(+id, updateProjectDto);
      return res.status(HttpStatus.OK).json({ statusCode: HttpStatus.OK, data: subProject });
    } catch (error) {
      throw new HttpException(error.message, HttpStatus.BAD_REQUEST);
    }
  }

  @Get(':projectId/permissions/:userId')
  @ApiBearerAuth('access-token')
  @ApiParam({ name: 'projectId', description: 'ID of the project' })
  @ApiParam({ name: 'userId', description: 'ID of the user' })
  async getProjectNameAndPermissions(
    @Param('projectId') projectId: string, 
    @Param('userId') userId: string, 
    @Res() res
  ) {
    try {
      const projectData = await this.projectsService.getProjectNameAndPermissions(+projectId, +userId);
      return res.status(HttpStatus.OK).json({ 
        statusCode: HttpStatus.OK, 
        data: {
          projectName: projectData.projectName,
          permissionSlugs: projectData.permissionSlugs,
          idOwner: projectData.idOwner
        }
      });
    } catch (error) {
      throw new HttpException(error.message, HttpStatus.BAD_REQUEST);
    }
  }
}
