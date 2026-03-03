import { Injectable } from '@nestjs/common';
import * as fs from 'fs';
import * as path from 'path';
import { PrismaService } from 'src/prisma/prisma.service';
import { CreateFileDto } from './dto/create-file.dto';
import { UpdateFileDto } from './dto/update-file.dto';

@Injectable()
export class FilesService {
  constructor(private prisma: PrismaService) {}

  async createFile(createFileDto: CreateFileDto) {
    const { name, folderId ,path , size} = createFileDto;
  
    return this.prisma.prismaClient.file.create({
      data: {
      path: path,
      size :size ,
        name,
        folder: {
          connect: { id: folderId }, // Use Prisma's `connect` to link the folder with the project
        },
      },
    });
  }
  
  async getFilesByFolder(folderId: string) {
    // Parse folderId to an integer before using it in the query
    const parsedFolderId = parseInt(folderId, 10);

    if (isNaN(parsedFolderId)) {
      throw new Error('Invalid folderId');
    }

    return this.prisma.prismaClient.file.findMany({
      where: { folderId: parsedFolderId },
    });
  }


  async updateFile(id: string,updatedFileDto : UpdateFileDto) {
    const idFile = parseInt(id, 10);

    return this.prisma.prismaClient.file.update({
      where: { id : idFile },
    data :  updatedFileDto,
    });
  }

  async deleteFile(id: string) {
    const idParse = parseInt(id); // Convert stringId to integer

    return this.prisma.prismaClient.file.delete({
      where: { id :idParse },
    });
  }

  async getFilesByProject(projectId: number) {
    return this.prisma.prismaClient.file.findMany({
      where: {
        folder: {
          projectId,
        },
      },
    });
  }

  async saveFile(file: Buffer, originalname: string): Promise<object> {
    const fileName = `${Date.now()}_${originalname}`;
    const path = `uploads/${fileName}`;
    try {
      fs.writeFileSync(path, file);
      let newFile  = await this.prisma.prismaClient.file.create({         data: { name: originalname, path: path },
      });
      return { path, id: newFile.id };
    } catch (error) {
      throw new Error(error.message || `Failed to Upload a file`);
    }
  }

}
