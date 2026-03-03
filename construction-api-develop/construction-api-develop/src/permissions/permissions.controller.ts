import { Controller, Get, Post, Body, Patch, Param, Delete, HttpException, HttpStatus, Res } from '@nestjs/common';
import { PermissionsService } from './permissions.service';
import { CreatePermissionDto } from './dto/create-permission.dto';
import { UpdatePermissionDto } from './dto/update-permission.dto';
import { ApiBearerAuth, ApiTags } from '@nestjs/swagger';
@ApiTags('permissions')
@Controller('permissions')
export class PermissionsController {
  constructor(private readonly permissionsService: PermissionsService) { }

  @Post()
  @ApiBearerAuth('access-token')
  async create(@Body() createPermissionDto: CreatePermissionDto, @Res() res) {
    try {
      const permission = await this.permissionsService.create(createPermissionDto);
      return res.status(HttpStatus.OK).json({ statusCode: HttpStatus.OK, id: permission, message: "Permission Created Successfully" });
    } catch (error) {
      throw new HttpException(error.message, HttpStatus.BAD_REQUEST);
    }
  }

  @Get()
  @ApiBearerAuth('access-token')
  async findAll(@Res() res) {
    try {
      const permissions = await this.permissionsService.findAll();
      return res.status(HttpStatus.OK).json({ statusCode: HttpStatus.OK, data: permissions });
    } catch (error) {
      throw new HttpException(error.message, HttpStatus.BAD_REQUEST);
    }
  }

  @Get(':id')
  @ApiBearerAuth('access-token')
  async findOne(@Param('id') id: string, @Res() res) {
    try {
      const permission = await this.permissionsService.findOne(+id);
      return res.status(HttpStatus.OK).json({ statusCode: HttpStatus.OK, data: permission });
    } catch (error) {
      throw new HttpException(error.message, HttpStatus.BAD_REQUEST);
    }
  }

  @Patch(':id')
  @ApiBearerAuth('access-token')
  async update(@Param('id') id: string, @Body() updatePermissionDto: UpdatePermissionDto, @Res() res) {
    try {
      const permission = await this.permissionsService.update(+id, updatePermissionDto);
      return res.status(HttpStatus.OK).json({ statusCode: HttpStatus.OK, id: permission, message: "Permission Updated Successfully" });
    } catch (error) {
      throw new HttpException(error.message, HttpStatus.BAD_REQUEST);
    }
  }

  @Delete(':id')
  @ApiBearerAuth('access-token')
  async remove(@Param('id') id: string, @Res() res) {
    try {
      const permission = await this.permissionsService.remove(+id);
      return res.status(HttpStatus.OK).json({ statusCode: HttpStatus.OK, id: permission, message: "Permission Deleted Successfully" });
    } catch (error) {
      throw new HttpException(error.message, HttpStatus.BAD_REQUEST);
    }
  }
}
