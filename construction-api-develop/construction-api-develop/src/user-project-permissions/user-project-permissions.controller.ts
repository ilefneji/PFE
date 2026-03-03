import { Controller, Get, Post, Body, Patch, Param, Delete, HttpException, HttpStatus, Res } from '@nestjs/common';
import { UserProjectPermissionsService } from './user-project-permissions.service';
import { CreateUserProjectPermissionDto } from './dto/create-user-project-permission.dto';
import { UpdateUserProjectPermissionDto } from './dto/update-user-project-permission.dto';
import { ApiBearerAuth, ApiTags } from '@nestjs/swagger';
@ApiTags('user-project-permissions')
@Controller('user-project-permissions')
export class UserProjectPermissionsController {
  constructor(private readonly userProjectPermissionsService: UserProjectPermissionsService) {}

  @Post()
  @ApiBearerAuth('access-token')
  async create(@Body() createUserProjectPermissionDto: CreateUserProjectPermissionDto, @Res() res) {
    try {
      const userProjectPermission = await this.userProjectPermissionsService.create(createUserProjectPermissionDto);
      return res.status(HttpStatus.OK).json({ statusCode: HttpStatus.OK, id: userProjectPermission, message: "User Project Permissions Created Successfully" });
    } catch (error) {
      throw new HttpException(error.message, HttpStatus.BAD_REQUEST);
    }
  }

  @Get()
  @ApiBearerAuth('access-token')
  async findAll(@Res() res) {
    try {
      const userProjectPermissions = await this.userProjectPermissionsService.findAll();
      return res.status(HttpStatus.OK).json({ statusCode: HttpStatus.OK, data: userProjectPermissions});
    } catch (error) {
      throw new HttpException(error.message, HttpStatus.BAD_REQUEST);
    }
  }

  @Get(':id')
  @ApiBearerAuth('access-token')
  async findOne(@Param('id') id: string, @Res() res) {
    try {
      const userProjectPermission = await this.userProjectPermissionsService.findOne(+id);
      return res.status(HttpStatus.OK).json({ statusCode: HttpStatus.OK, data: userProjectPermission});
    } catch (error) {
      throw new HttpException(error.message, HttpStatus.BAD_REQUEST);
    }
  }

  @Patch(':id')
  @ApiBearerAuth('access-token')
  async update(@Param('id') id: string, @Body() updateUserProjectPermissionDto: UpdateUserProjectPermissionDto, @Res() res) {
    try {
      const userProjectPermission = await this.userProjectPermissionsService.update(+id, updateUserProjectPermissionDto);
      return res.status(HttpStatus.OK).json({ statusCode: HttpStatus.OK, id: userProjectPermission, message: "User Project Permissions Updated Successfully"});
    } catch (error) {
      throw new HttpException(error.message, HttpStatus.BAD_REQUEST);
    }
  }

  @Delete(':id')
  @ApiBearerAuth('access-token')
  async remove(@Param('id') id: string, @Res() res) {
    try {
      const userProjectPermission = await this.userProjectPermissionsService.remove(+id);
      return res.status(HttpStatus.OK).json({ statusCode: HttpStatus.OK, id: userProjectPermission, message: "User Project Permissions Deleted Successfully"});
    } catch (error) {
      throw new HttpException(error.message, HttpStatus.BAD_REQUEST);
    }
  }
}
