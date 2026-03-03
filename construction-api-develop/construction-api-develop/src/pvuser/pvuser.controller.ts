import {
  Controller,
  Get,
  Post,
  Patch,
  Delete,
  Param,
  Body,
  ParseIntPipe,
} from '@nestjs/common';
import { PVUserService } from './pvuser.service';
import { AddPVUserDto } from './dto/create-pvuser.dto';
import { UpdatePVUserDto } from './dto/update-pvuser.dto';
import { ApiBearerAuth, ApiTags } from '@nestjs/swagger';


@ApiTags('pv-users')
@Controller('pv-users')
export class PVUserController {
  constructor(private readonly pvUserService: PVUserService) {}

  // Add a user to a PV
  @Post()
  @ApiBearerAuth('access-token')

  async addUserToPV(@Body() addPVUserDto: AddPVUserDto) {
    return this.pvUserService.addUserToPV(addPVUserDto);
  }

  // Get all PVUsers
  @Get()
  @ApiBearerAuth('access-token')

  async getAllPVUsers() {
    return this.pvUserService.getAllPVUsers();
  }

  // Get a single PVUser by ID
  @Get(':id')
  @ApiBearerAuth('access-token')

  async getPVUserById(@Param('id', ParseIntPipe) id: number) {
    return this.pvUserService.getPVUserById(id);
  }

  // Update approval status for a PVUser
  @Patch(':id/approval')
  @ApiBearerAuth('access-token')

  async updateApproval(
    @Param('id', ParseIntPipe) id: number,
    @Body() updatePVUserDto: UpdatePVUserDto,
  ) {
    return this.pvUserService.updateApproval(id, updatePVUserDto);
  }

  // Delete a PVUser
  @Delete(':id')
  @ApiBearerAuth('access-token')

  async deletePVUser(@Param('id', ParseIntPipe) id: number) {
    return this.pvUserService.deletePVUser(id);
  }
}
