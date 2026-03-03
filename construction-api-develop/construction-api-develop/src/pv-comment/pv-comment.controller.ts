import { Controller, Get, Post, Body, Patch, Param, Delete, Res, StreamableFile } from '@nestjs/common';
import { PvCommentService } from './pv-comment.service';
import { CreatePvCommentDto } from './dto/create-pv-comment.dto';
import { UpdatePvCommentDto } from './dto/update-pv-comment.dto';
import { AddCommentDto } from './dto/add-comment.dto';
import { UpdateCommentDto } from './dto/update-comment.dto';
import { PrintPvCommentDto } from './dto/print-pv-comment.dto';
import { FindByProjectDto } from './dto/find-by-project.dto';
import { ApiTags, ApiOperation, ApiResponse, ApiParam } from '@nestjs/swagger';
import { Response } from 'express';
import * as fs from 'fs';

@ApiTags('pv-comment')
@Controller('pv-comment')
export class PvCommentController {
  constructor(private readonly pvCommentService: PvCommentService) {}

  @Post()
  create(@Body() createPvCommentDto: CreatePvCommentDto) {
    return this.pvCommentService.create(createPvCommentDto);
  }

  @Get()
  findAll() {
    return this.pvCommentService.findAll();
  }

  @Get('event/:eventId')
  findByEventId(@Param('eventId') eventId: string) {
    return this.pvCommentService.findByEventId(+eventId);
  }

  @Get('user/:userId')
  findByUserId(@Param('userId') userId: string) {
    return this.pvCommentService.findByUserId(+userId);
  }

  @Get('project/:projectId')
  @ApiOperation({ summary: 'Find all PV comments by project ID' })
  @ApiResponse({ status: 200, description: 'Returns all PV comments for a specific project' })
  findByProjectId(@Param('projectId') projectId: string) {
    return this.pvCommentService.findByProjectId(+projectId);
  }

  @Get(':id')
  findOne(@Param('id') id: string) {
    return this.pvCommentService.findOne(+id);
  }

  @Patch(':id')
  update(@Param('id') id: string, @Body() updatePvCommentDto: UpdatePvCommentDto) {
    return this.pvCommentService.update(+id, updatePvCommentDto);
  }

  @Delete(':id')
  remove(@Param('id') id: string) {
    return this.pvCommentService.remove(+id);
  }

  @Post('comment')
  addComment(@Body() addCommentDto: AddCommentDto) {
    return this.pvCommentService.addComment(addCommentDto);
  }

  @Get('comments/:pvCommentId')
  getCommentsByPvCommentId(@Param('pvCommentId') pvCommentId: string) {
    return this.pvCommentService.getCommentsByPvCommentId(+pvCommentId);
  }

  @Delete('comment/:id')
  deleteComment(@Param('id') id: string) {
    return this.pvCommentService.deleteComment(+id);
  }

  @Patch('comment')
  @ApiOperation({ summary: 'Update a comment' })
  @ApiResponse({ status: 200, description: 'Comment updated successfully' })
  updateComment(@Body() updateCommentDto: UpdateCommentDto) {
    return this.pvCommentService.updateComment(updateCommentDto);
  }

  @Get('comment/:id')
  @ApiOperation({ summary: 'Get a comment by ID' })
  @ApiResponse({ status: 200, description: 'Returns the comment with the specified ID' })
  getCommentById(@Param('id') id: string) {
    return this.pvCommentService.getCommentById(+id);
  }

  @Get('print/:id')
  @ApiOperation({ summary: 'Generate and download a PDF for a PV Comment' })
  @ApiResponse({ status: 200, description: 'PDF generated and streamed for download' })
  @ApiParam({ name: 'id', description: 'ID of the PV Comment to print' })
  async printPvComment(
    @Param('id') pvCommentId: string,
    @Res({ passthrough: true }) res: Response
  ): Promise<StreamableFile> {
    const { filePath, fileName } = await this.pvCommentService.generatePvCommentPdf({ pvCommentId: +pvCommentId });
    
    // Set response headers for file download
    res.set({
      'Content-Type': 'application/pdf',
      'Content-Disposition': `attachment; filename="${fileName}"`,
    });
    
    // Create a readable stream from the file and return it as a StreamableFile
    const fileStream = fs.createReadStream(filePath);
    return new StreamableFile(fileStream);
  }
}
