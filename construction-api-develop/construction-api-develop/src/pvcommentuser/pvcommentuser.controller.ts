import { Controller, Get, Post, Body, Patch, Param, Delete, HttpCode, HttpStatus } from '@nestjs/common';
import { ApiTags, ApiOperation, ApiResponse, ApiParam, ApiBody } from '@nestjs/swagger';
import { PvcommentuserService } from './pvcommentuser.service';
import { CreatePvcommentuserDto } from './dto/create-pvcommentuser.dto';
import { UpdatePvcommentuserDto } from './dto/update-pvcommentuser.dto';
import { UpdateBatchPvcommentuserDto } from './dto/update-batch-pvcommentuser.dto';
import { CreateBatchPvcommentuserDto } from './dto/create-batch-pvcommentuser.dto';

@ApiTags('PV Comment Users')
@Controller('pvcommentuser')
export class PvcommentuserController {
  constructor(private readonly pvcommentuserService: PvcommentuserService) {}

  @Post()
  @ApiOperation({ summary: 'Create a new PV Comment User association' })
  @ApiBody({ type: CreatePvcommentuserDto })
  @ApiResponse({ status: 201, description: 'The PV Comment User has been successfully created.' })
  @ApiResponse({ status: 404, description: 'User or PV Comment not found.' })
  create(@Body() createPvcommentuserDto: CreatePvcommentuserDto) {
    return this.pvcommentuserService.create(createPvcommentuserDto);
  }

  @Get()
  @ApiOperation({ summary: 'Get all PV Comment User associations' })
  @ApiResponse({ status: 200, description: 'List of all PV Comment User associations.' })
  findAll() {
    return this.pvcommentuserService.findAll();
  }

  @Get('by-pv-comment/:pvCommentId')
  @ApiOperation({ summary: 'Get all users associated with a specific PV Comment' })
  @ApiParam({ name: 'pvCommentId', description: 'ID of the PV Comment' })
  @ApiResponse({ status: 200, description: 'List of users associated with the PV Comment.' })
  @ApiResponse({ status: 404, description: 'PV Comment not found.' })
  findByPvCommentId(@Param('pvCommentId') pvCommentId: string) {
    return this.pvcommentuserService.findByPvCommentId(+pvCommentId);
  }

  @Get(':id')
  @ApiOperation({ summary: 'Get a specific PV Comment User association by ID' })
  @ApiParam({ name: 'id', description: 'ID of the PV Comment User association' })
  @ApiResponse({ status: 200, description: 'The PV Comment User association.' })
  @ApiResponse({ status: 404, description: 'PV Comment User association not found.' })
  findOne(@Param('id') id: string) {
    return this.pvcommentuserService.findOne(+id);
  }

  @Patch(':id')
  @ApiOperation({ summary: 'Update a PV Comment User association' })
  @ApiParam({ name: 'id', description: 'ID of the PV Comment User association to update' })
  @ApiBody({ type: UpdatePvcommentuserDto })
  @ApiResponse({ status: 200, description: 'The updated PV Comment User association.' })
  @ApiResponse({ status: 404, description: 'PV Comment User association not found.' })
  update(@Param('id') id: string, @Body() updatePvcommentuserDto: UpdatePvcommentuserDto) {
    return this.pvcommentuserService.update(+id, updatePvcommentuserDto);
  }

  @Delete(':id')
  @ApiOperation({ summary: 'Delete a PV Comment User association' })
  @ApiParam({ name: 'id', description: 'ID of the PV Comment User association to delete' })
  @ApiResponse({ status: 200, description: 'The deleted PV Comment User association.' })
  @ApiResponse({ status: 404, description: 'PV Comment User association not found.' })
  remove(@Param('id') id: string) {
    return this.pvcommentuserService.remove(+id);
  }
  
  @Post('batch-update')
  @HttpCode(HttpStatus.OK)
  @ApiOperation({ summary: 'Update multiple PV Comment User associations in a batch' })
  @ApiBody({ type: UpdateBatchPvcommentuserDto })
  @ApiResponse({ status: 200, description: 'The updated PV Comment User associations.' })
  updateBatch(@Body() updateBatchDto: UpdateBatchPvcommentuserDto) {
    return this.pvcommentuserService.updateBatch(updateBatchDto.items);
  }
  
  @Post('batch-create')
  @HttpCode(HttpStatus.CREATED)
  @ApiOperation({ summary: 'Create multiple PV Comment User associations in a batch' })
  @ApiBody({ type: CreateBatchPvcommentuserDto })
  @ApiResponse({ status: 201, description: 'The created PV Comment User associations.' })
  @ApiResponse({ status: 404, description: 'PV Comment or User not found.' })
  createBatch(@Body() createBatchDto: CreateBatchPvcommentuserDto) {
    return this.pvcommentuserService.createBatch(createBatchDto.pvId, createBatchDto.users);
  }
}
