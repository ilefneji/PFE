import { Injectable } from '@nestjs/common';
import { PrismaService } from 'src/prisma/prisma.service';
import { CreateFolderDto } from './dto/create-folder.dto';
import { UpdateFolderDto } from './dto/update-folder.dto';

@Injectable()
export class FolderService {
  constructor(private prisma: PrismaService) {}

  async createFolder(createFolderDto: CreateFolderDto) {
    const { name, projectId, parentId } = createFolderDto;

    return this.prisma.prismaClient.folder.create({
      data: {
        name,
        project: projectId ? { connect: { id: projectId } } : undefined, // Link to project if projectId is provided
        parent: parentId ? { connect: { id: parentId } } : undefined, // Link to parent folder if parentId is provided
      },
    });
  }

  async getFoldersByProject(projectId: number) {
    return this.prisma.prismaClient.folder.findMany({
      where: { projectId },
      include: {
        files: true, // Include files in the top-level folder
        _count: {
          select: {
            files: true, // Count the number of files in the top-level folder
          },
        },
        children: {
          include: {
            files: true, // Include files in each subfolder
            _count: {
              select: {
                files: true, // Count the number of files in each subfolder
              },
            },
          },
        },
      },
    });
  }

  async getProjectTree(projectId: number): Promise<any[]> {
    // Recursive function to fetch subfolders
    const fetchSubfolders = async (parentId: number | null): Promise<any[]> => {
      const folders = await this.prisma.prismaClient.folder.findMany({
        where: {
          projectId: projectId,
          parentId: parentId,
        },
        include: {
          files: true,
          _count: {
            select: {
              files: true,
              children: true, // Counting subfolders
            },
          },
          children: false, // Do not include direct children, only subfolders
        },
      });
  
      // Recursively fetch subfolders for each folder
      for (let folder of folders) {
        const subfolders = await fetchSubfolders(folder.id); // Recursively get subfolders
        (folder as any).subfolders = subfolders; // Type assertion to allow dynamic property
      }
  
      return folders;
    };
  
    // Fetch the root folders (parentId is null)
    const folders = await fetchSubfolders(null);
  
    // Return folders mapped to the desired structure
    return folders.map(folder => ({
      id: folder.id,
      name: folder.name,
      createdAt : folder.createdAt,
      updatedAt : folder.createdAt,
      fileCount: folder._count.files,
      subfolderCount: folder._count.children, // This is the count of subfolders
      files: folder.files,
      subfolders: folder.subfolders, // Ensure only subfolders are included
    }));
  }
  
  
  
  
  
  async getFolderById(folderId: number) {
    return this.prisma.prismaClient.folder.findUnique({
      where: { id: folderId },
      include: {
        files: true, // Include files in the folder
        children: true, // Include subfolders for this folder
      },
    });
  }

  async updateFolder(id: number, updateFolderDto: UpdateFolderDto) {
    return this.prisma.prismaClient.folder.update({
      where: { id },
      data: {
        name: updateFolderDto.name, // Only update the name if provided
      },
    });
  }

  async deleteFolder(id: number) {
    // First, delete all files in the folder if necessary
    await this.prisma.prismaClient.file.deleteMany({
      where: { folderId: id },
    });
  
    // Optionally, recursively delete all subfolders before deleting the folder
    await this.deleteSubFolders(id);
  
    // Now delete the folder
    return this.prisma.prismaClient.folder.delete({
      where: { id },
    });
  }
  
  async deleteSubFolders(parentId: number) {
    const subFolders = await this.prisma.prismaClient.folder.findMany({
      where: { parentId },
    });
  
    for (const subFolder of subFolders) {
      await this.deleteSubFolders(subFolder.id); // Recursive delete
      await this.prisma.prismaClient.folder.delete({
        where: { id: subFolder.id },
      });
    }
  }
  
}
