import {
  Controller,
  Post,
  Get,
  Patch,
  Param,
  Body,
  ParseIntPipe,
  Delete,
  Res,
  BadRequestException,
} from '@nestjs/common';
import { PVService } from './pv.service';
import { CreatePvDto } from './dto/create-pv.dto';
import { UpdateApprovalDto } from './dto/update-approval.dto';
import { AddUserToPVDto } from './dto/add-user-to-pv.dto';
import { ApiBearerAuth, ApiOperation, ApiParam, ApiResponse, ApiTags } from '@nestjs/swagger';
import { Response } from 'express';

@ApiTags('pvs')
@Controller('pvs')
export class PVController {
  constructor(private readonly pvService: PVService) {}

  // Create a new PV
  @Post()
  @ApiBearerAuth('access-token')

  async createPV(@Body() createPVDto: CreatePvDto) {
    return this.pvService.createPV(createPVDto);
  }

  // Get all PVs (optional: with their users)
  @Get()
  @ApiBearerAuth('access-token')

  async getAllPVs() {
    return this.pvService.getAllPVs();
  }

  // Get a single PV by ID
  @Get(':id')
  @ApiBearerAuth('access-token')

  async getPVById(@Param('id', ParseIntPipe) id: number) {
    return this.pvService.getPVById(id);
  }

  // Add a user to a PV
  @Post(':pvId/users')
  @ApiBearerAuth('access-token')

  async addUserToPV(
    @Param('pvId', ParseIntPipe) pvId: number,
    @Body() addUserToPVDto: AddUserToPVDto,
  ) {
    return this.pvService.addUserToPV(pvId, addUserToPVDto);
  }

  @Get('user/:idUser')
  @ApiBearerAuth('access-token')
  async getAllPVsByUserId(@Param('idUser', ParseIntPipe) idUser: number) {
    return this.pvService.getAllPVsByUserId(idUser);
  }
  
  @Get('event/:eventId')
  @ApiBearerAuth('access-token')
  async getAllPVsByEventId(@Param('eventId', ParseIntPipe) eventId: number) {
    return this.pvService.getAllPVsByEventId(eventId);
  }
 // Update approval status for a user in a PV
 @Patch(':pvUserId/:pvid/approval')
 @ApiBearerAuth('access-token') // If you're using authorization tokens
 async updateApproval(
   @Param('pvUserId', ParseIntPipe) pvUserId: number, // Parse pvUserId as an integer
   @Param('pvid', ParseIntPipe) pvid: number, // Parse pvid as an integer
   @Body() updateApprovalDto: UpdateApprovalDto, // Body contains the approval data
 ) {
   try {
     return await this.pvService.updateApproval(pvUserId, pvid, updateApprovalDto);
   } catch (error) {
     throw new Error(`Error updating approval: ${error.message}`);
   }
 }

  // Delete a PV
  @Delete(':id')
  @ApiBearerAuth('access-token')
  async deletePV(@Param('id', ParseIntPipe) id: number) {
    return this.pvService.deletePV(id);
  }

  @Get('print/:id')
  @ApiBearerAuth('access-token')
  async printPV(@Param('id') id: string, @Res() res: Response) {
    const numericId = parseInt(id, 10);
    if (isNaN(numericId)) {
      throw new BadRequestException('Invalid ID format, must be a number.');
    }
  
    return this.pvService.imprimerPV(numericId, res);
  }
  
  @Get('project/:projectId')
  @ApiBearerAuth('access-token')
  @ApiOperation({ summary: 'Get all PVs by project ID' })
  @ApiParam({ name: 'projectId', type: 'number', description: 'Project ID' })
  @ApiResponse({ status: 200, description: 'Returns all PVs associated with the specified project' })
  async getAllPVsByProjectId(@Param('projectId', ParseIntPipe) projectId: number) {
    return this.pvService.getAllPVsByProjectId(projectId);
  }
}

