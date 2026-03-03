import { Injectable } from '@nestjs/common';
import { CreateEventItemDto } from './dto/create-event-item.dto';
import { UpdateEventItemDto } from './dto/update-event-item.dto';
import { PrismaService } from '../prisma/prisma.service';
@Injectable()
export class EventItemsService {
  constructor(private prisma: PrismaService) {}

  async create(createEventItemDto: CreateEventItemDto) {
    try {
      const eventItem = await this.prisma.prismaClient.eventItem.create({data: createEventItemDto});
      return eventItem.id;
    } catch (error) {
      throw new Error(error.message || `Failed to Create Event Item`);
    }
  }

  async findAll() {
    try {
      const eventItems = await this.prisma.prismaClient.eventItem.findMany();
      return eventItems;
    } catch (error) {
      throw new Error(error.message || "Event Items to All Controls");
    }
  }

  async findOne(id: number) {
    try {
      const eventItem = await this.prisma.prismaClient.eventItem.findFirst({ where: { id } });
      if(eventItem) {
        return eventItem;
      } else {
        throw new Error(`Failed to Find Event Item ${id}`);
      }
    } catch (error) {
      throw new Error(error.message || `Failed to Find Event Item ${id}`);
    }
  }

  async update(id: number, updateEventItemDto: UpdateEventItemDto) {
    try {
      const eventItem = await this.prisma.prismaClient.eventItem.update({ where: { id }, data: updateEventItemDto});
      return eventItem.id;
    } catch (error) {
      throw new Error(error.message || `Failed to Update Event Item ${id}`);
    }
  }

  async remove(id: number) {
    try {
      await this.prisma.prismaClient.eventItem.delete({ where: { id }});
      return id;
    } catch (error) {
      throw new Error(error.message || `Failed to delete Event Item ${id}`);
    }
  }
}