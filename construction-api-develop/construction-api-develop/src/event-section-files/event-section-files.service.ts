import { Injectable } from '@nestjs/common';
import { CreateEventSectionFileDto } from './dto/create-event-section-file.dto';
import { UpdateEventSectionFileDto } from './dto/update-event-section-file.dto';
import { PrismaService } from '../prisma/prisma.service';
@Injectable()
export class EventSectionFilesService {
  constructor(private prisma: PrismaService) {}

  async create(createEventSectionFileDto: CreateEventSectionFileDto) {
    try {
      const eventSectionFile = await this.prisma.prismaClient.eventSectionFile.create({data: createEventSectionFileDto});
      return eventSectionFile.id
    } catch (error) {
      throw new Error(error.message || `Failed to Create Event File`);
    }
  }

  async findAll() {
    try {
      const eventSectionFiles = await this.prisma.prismaClient.eventSectionFile.findMany();
      return eventSectionFiles;
    } catch (error) {
      throw new Error(error.message || `Failed to Find All Event Files`);
    }
  }

  async findOne(id: number) {
    try {
      const eventSectionFile = await this.prisma.prismaClient.eventSectionFile.findFirst({ where: { id } });
      if(eventSectionFile) {
        return eventSectionFile;
      } else {
        throw new Error(`Failed to Find Event File ${id}` );
      }
    } catch (error) {
      throw new Error(error.message || `Failed to Find Event File ${id}` );
    }
  }

  async update(id: number, updateEventSectionFileDto: UpdateEventSectionFileDto) {
    try {
      const eventSectionFile = await this.prisma.prismaClient.eventSectionFile.update({ where: { id }, data: updateEventSectionFileDto});
      return eventSectionFile.id;
    } catch (error) {
      throw new Error(error.message || `Failed to Update Event File ${id}` );
    }
  }

  async remove(id: number) {
    try {
      await this.prisma.prismaClient.eventSectionFile.delete({ where: { id }});
      return id;
    } catch (error) {
      throw new Error(error.message || `Failed to Delete Event File ${id}` );
    }
  }
}