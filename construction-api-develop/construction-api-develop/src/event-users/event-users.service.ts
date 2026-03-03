import { Injectable } from '@nestjs/common';
import { CreateEventUserDto } from './dto/create-event-user.dto';
import { UpdateEventUserDto } from './dto/update-event-user.dto';
import { PrismaService } from '../prisma/prisma.service';
@Injectable()
export class EventUsersService {
  constructor(private prisma: PrismaService) {}

  async create(createEventUserDto: CreateEventUserDto) {
    try {
      const eventUser = await this.prisma.prismaClient.eventUser.create({data: createEventUserDto});
      return eventUser.id;
    } catch (error) {
      throw new Error(error.message || `Failed to Create Event User`);
    }
  }

  async findAll() {
    try {
      const eventUsers = await this.prisma.prismaClient.eventUser.findMany();
      return eventUsers;
    } catch (error) {
      throw new Error(error.message || "Event Files to All Controls");
    }
  }

  async findOne(id: number) {
    try {
      const eventUser = await this.prisma.prismaClient.eventUser.findFirst({ where: { id } });
      if(eventUser) {
        return eventUser;
      } else {
        throw new Error(`Failed to Find Event User ${id}`);
      }
    } catch (error) {
      throw new Error(error.message || `Failed to Find Event User ${id}`);
    }
  }

  async update(id: number, updateEventUserDto: UpdateEventUserDto) {
    try {
      const eventUser = await this.prisma.prismaClient.eventUser.update({ where: { id }, data: updateEventUserDto});
      return eventUser.id;
    } catch (error) {
      throw new Error(error.message || `Failed to Update Event User ${id}`);
    }
  }

  async remove(id: number) {
    try {
      await this.prisma.prismaClient.eventUser.delete({ where: { id }});
      return id;
    } catch (error) {
      throw new Error(error.message || `Failed to delete Event User ${id}`);
    }
  }
}