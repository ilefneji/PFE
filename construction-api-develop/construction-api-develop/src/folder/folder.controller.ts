import { Controller, Get, Post, Body, Param, Patch, Delete, Query, ParseIntPipe } from '@nestjs/common';
import { FolderService } from './folder.service';
import { CreateFolderDto } from './dto/create-folder.dto';
import { UpdateFolderDto } from './dto/update-folder.dto';
import { ApiTags } from '@nestjs/swagger';

@ApiTags('folders')
@Controller('folders')
export class FolderController {
  constructor(private readonly folderService: FolderService) {}

  @Post()
  create(@Body() createFolderDto: CreateFolderDto) {
    return this.folderService.createFolder(createFolderDto);
  }

  @Get('tree/:projectId')
   getFolderTree(
    @Param('projectId', ParseIntPipe) projectId: number, // Use @Param for projectId
  ) {
    return this.folderService.getProjectTree(projectId); // Call the updated service method
  }

  @Get('project/:projectId')
  getFoldersByProject(@Param('projectId') projectId: number) {
    return this.folderService.getFoldersByProject(+projectId);
  }

  @Get(':id')
  getFolderById(@Param('id') id: number) {
    return this.folderService.getFolderById(+id);
  }

  @Patch(':id')
  updateFolder(@Param('id') id: number, @Body() updateFolderDto: UpdateFolderDto) {
    return this.folderService.updateFolder(+id, updateFolderDto);
  }

  @Delete(':id')
  deleteFolder(@Param('id') id: number) {
    return this.folderService.deleteFolder(+id);
  }
}
