import { Controller, Get, Post, Body, Patch, Param, Delete, Res, HttpStatus, HttpException, Req } from '@nestjs/common';
import { OrganizationsService } from './organizations.service';
import { CreateOrganizationDto } from './dto/create-organization.dto';
import { UpdateOrganizationDto } from './dto/update-organization.dto';
import { ApiBearerAuth, ApiTags } from '@nestjs/swagger';
@ApiTags('organizations')
@Controller('organizations')
export class OrganizationsController {
  constructor(private readonly organizationsService: OrganizationsService) {}

  @Post()
  async create(@Body() createOrganizationDto: CreateOrganizationDto, @Res() res) {
    try {
      const organization = await this.organizationsService.create(createOrganizationDto);
      return res.status(HttpStatus.OK).json({ statusCode: HttpStatus.OK, data: organization, message: "Organization Created Successfully" });
    } catch (error) {
      throw new HttpException(error.message, HttpStatus.BAD_REQUEST);
    }
  }

  @Get()
  async findAll(@Res() res) {
    try {
      const organizations = await this.organizationsService.findAll();
      return res.status(HttpStatus.OK).json({ statusCode: HttpStatus.OK, data: organizations });
    } catch (error) {
      throw new HttpException(error.message, HttpStatus.BAD_REQUEST);
    }
  }

  @Get(':id')
  async findOne(@Param('id') id: string, @Res() res) {
    try {
      const organization = await this.organizationsService.findOne(+id);
      return res.status(HttpStatus.OK).json({ statusCode: HttpStatus.OK, data: organization });
    } catch (error) {
      throw new HttpException(error.message, HttpStatus.BAD_REQUEST);
    }
  }

  

  @Get('stats/total')
  @ApiBearerAuth('access-token')
  async getTotalCounts(@Req() req, @Res() res) {
    try {
      // Get the userId from the request object (set by AuthMiddleware)
      const userId = req.userId;
      
      if (!userId) {
        return res.status(HttpStatus.UNAUTHORIZED).json({
          statusCode: HttpStatus.UNAUTHORIZED,
          message: 'Authentication required'
        });
      }
      
      const counts = await this.organizationsService.getTotalCounts();
      return res.status(HttpStatus.OK).json({ 
        statusCode: HttpStatus.OK, 
        data: counts 
      });
    } catch (error) {
      throw new HttpException(error.message, HttpStatus.BAD_REQUEST);
    }
  }

  @Patch(':id')
  async update(@Param('id') id: string, @Body() updateOrganizationDto: UpdateOrganizationDto, @Res() res) {
    try {
      const organization = await this.organizationsService.update(+id, updateOrganizationDto);
      return res.status(HttpStatus.OK).json({ statusCode: HttpStatus.OK, id: organization, message: "Organization Updated Successfully" });
    } catch (error) {
      throw new HttpException(error.message, HttpStatus.BAD_REQUEST);
    }
  }

  @Delete(':id')
  async remove(@Param('id') id: string, @Res() res) {
    try {
      const organization = await this.organizationsService.remove(+id);
      return res.status(HttpStatus.OK).json({ statusCode: HttpStatus.OK, id: organization, message: "Organization Deleted Successfully" });
    } catch (error) {
      throw new HttpException(error.message, HttpStatus.BAD_REQUEST);
    }
  }
}
