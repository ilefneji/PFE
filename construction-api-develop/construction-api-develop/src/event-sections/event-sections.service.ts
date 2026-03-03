import { Injectable } from '@nestjs/common';
import { CreateEventSectionDto } from './dto/create-event-section.dto';
import { UpdateEventSectionDto } from './dto/update-event-section.dto';
import { PrismaService } from '../prisma/prisma.service';
@Injectable()
export class EventSectionsService {
  constructor(private prisma: PrismaService) {}

  async create(createEventSectionDto: CreateEventSectionDto) {
    try {
      const { listIdEventItems, listIdEventSectionFiles, ...eventSectionData } = createEventSectionDto;

      const eventSection = await this.prisma.prismaClient.eventSection.create({ data: eventSectionData });
      if (listIdEventItems) {
        const eventSectionItem = await this.prisma.prismaClient.eventItem.updateMany({ 
          where: { id: { in: listIdEventItems } }, 
          data: { eventSectionId: eventSection.id } 
        });
      }
      if (listIdEventSectionFiles?.length) {
        const listIdEventSectionFilesData = listIdEventSectionFiles.map(el => ({
          fileId: el,
          eventSectionId: eventSection.id
        }))
        const userProjectRole = await this.prisma.prismaClient.eventSectionFile.createMany({ data: listIdEventSectionFilesData });
      }
      return eventSection.id;
    } catch (error) {
      throw new Error(error.message || `Failed to Create Event Item`);
    }
  }

  async findAll() {
    try {
      const eventSections = await this.prisma.prismaClient.eventSection.findMany({
        include: {
          eventItems: true
        }
      });
      return eventSections;
    } catch (error) {
      throw new Error(error.message || "Event Items to All Controls");
    }
  }

  async findOne(id: number) {
    try {
      const eventSection = await this.prisma.prismaClient.eventSection.findFirst({ where: { id }, include: { eventItems: true } });
      if (eventSection) {
        return eventSection;
      } else {
        throw new Error(`Failed to Find Event Item ${id}`);
      }
    } catch (error) {
      throw new Error(error.message || `Failed to Find Event Item ${id}`);
    }
  }

  async update(id: number, updateEventSectionDto: UpdateEventSectionDto) {
    try {
      const { listIdEventItems, listIdEventSectionFiles, ...eventSectionData } = updateEventSectionDto;

      const eventSection = await this.prisma.prismaClient.eventSection.update({ where: { id }, data: eventSectionData });

      if (listIdEventItems) {
        await this.prisma.prismaClient.eventItem.deleteMany({ where: { id: { in: listIdEventItems } }})
        const eventSectionItem = await this.prisma.prismaClient.eventItem.updateMany({ 
          where: { id: { in: listIdEventItems } }, 
          data: { eventSectionId: eventSection.id } 
        });
      }
      if (listIdEventSectionFiles?.length) {
        await this.prisma.prismaClient.eventSectionFile.deleteMany({ where: { eventSectionId: eventSection.id }})
        const listIdEventSectionFilesData = listIdEventSectionFiles.map(el => ({
          fileId: el,
          eventSectionId: eventSection.id
        }))
        const userProjectRole = await this.prisma.prismaClient.eventSectionFile.createMany({ data: listIdEventSectionFilesData });
      }
      return eventSection.id;
    } catch (error) {
      throw new Error(error.message || `Failed to Update Event Item ${id}`);
    }
  }

  async remove(id: number) {
    try {
      await this.prisma.prismaClient.eventSection.delete({ where: { id } });
      return id;
    } catch (error) {
      throw new Error(error.message || `Failed to delete Event Item ${id}`);
    }
  }
}