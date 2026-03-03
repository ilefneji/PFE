import { Controller, HttpException, HttpStatus, Post, UploadedFile, UseInterceptors, Res, Get, Param, Delete, Body, Put, Patch } from '@nestjs/common';
import { FileInterceptor } from '@nestjs/platform-express';
import { FilesService } from './files.service';
import { Multer } from 'multer';
import { ApiBearerAuth, ApiOperation, ApiTags } from '@nestjs/swagger';
import { CreateFileDto } from './dto/create-file.dto';
import { UpdateFileDto } from './dto/update-file.dto';

@ApiTags('files')
@Controller('files')
export class FilesController {
  constructor(private readonly filesService: FilesService) { }
  @Post('upload')
  @UseInterceptors(FileInterceptor('file'))
  async uploadFile(@UploadedFile() file: Multer.File, @Res() res) {
    try {
      const result = await this.filesService.saveFile(file.buffer, file.originalname);
      return res.status(HttpStatus.OK).json({ statusCode: HttpStatus.OK, data: result });
    } catch (error) {
      throw new HttpException(error.message, HttpStatus.BAD_REQUEST);
    }
  }

  @Post()
  @ApiBearerAuth('access-token')
  @ApiOperation({ summary: 'Create a new file or folder' })
    async create(@Body() createFileDto: CreateFileDto) {
    return this.filesService.createFile(createFileDto);
  }
  // Endpoint to get all files by folderId
  @Get('folder/:folderId')
  @ApiBearerAuth('access-token')
  async getFilesByFolder(@Param('folderId') folderId: string) {
    try {
      const files = await this.filesService.getFilesByFolder(folderId);
      return files;
    } catch (error) {
      console.error('Error fetching files:', error);
      throw new Error('Failed to retrieve files');
    }
  }
  

  // Endpoint to get all files by projectId
  @Get('project/:projectId')
  @ApiBearerAuth('access-token')

  async getFilesByProject(@Param('projectId') projectId: number) {
    const files = await this.filesService.getFilesByProject(projectId);
    return files;
  }

  // Endpoint to update a file by id
  @Patch(':id')
  @ApiBearerAuth('access-token')

  async updateFile(
    @Param('id') id: string,
    @Body() updatedFileDto : UpdateFileDto
  ) {
    const updatedFile = await this.filesService.updateFile(id, updatedFileDto);
    return { message: 'File updated successfully', updatedFile };
  }

  // Endpoint to delete a file by id
  @Delete(':id')
  @ApiBearerAuth('access-token')

  async deleteFile(@Param('id') id: string) {
    await this.filesService.deleteFile(id);
    return { message: 'File deleted successfully' };
  }
}