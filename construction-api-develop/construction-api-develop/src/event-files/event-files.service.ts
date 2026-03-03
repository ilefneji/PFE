import { Injectable } from '@nestjs/common';
import { CreateEventFileDto } from './dto/create-event-file.dto';
import { UpdateEventFileDto } from './dto/update-event-file.dto';
import { PrismaService } from '../prisma/prisma.service';
@Injectable()
export class EventFilesService {
  constructor(private prisma: PrismaService) {}

  async create(createEventFileDto: CreateEventFileDto) {
    try {
      const eventFile = await this.prisma.prismaClient.eventFile.create({data: createEventFileDto});
      return eventFile.id
    } catch (error) {
      throw new Error(error.message || `Failed to Create Event File`);
    }
  }

  async findAll() {
    try {
      const eventFiles = await this.prisma.prismaClient.eventFile.findMany();
      return eventFiles;
    } catch (error) {
      throw new Error(error.message || `Failed to Find All Event Files`);
    }
  }

  async findOne(id: number) {
    try {
      const eventFile = await this.prisma.prismaClient.eventFile.findFirst({ where: { id } });
      if(eventFile) {
        return eventFile;
      } else {
        throw new Error(`Failed to Find Event File ${id}` );
      }
    } catch (error) {
      throw new Error(error.message || `Failed to Find Event File ${id}` );
    }
  }

  async update(id: number, updateEventFileDto: UpdateEventFileDto) {
    try {
      const eventFile = await this.prisma.prismaClient.eventFile.update({ where: { id }, data: updateEventFileDto});
      return eventFile.id;
    } catch (error) {
      throw new Error(error.message || `Failed to Update Event File ${id}` );
    }
  }

  async remove(id: number) {
    try {
      await this.prisma.prismaClient.eventFile.delete({ where: { id }});
      return id;
    } catch (error) {
      throw new Error(error.message || `Failed to Delete Event File ${id}` );
    }
  }
}