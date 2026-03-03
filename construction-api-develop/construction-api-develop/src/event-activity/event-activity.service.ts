import { Injectable } from '@nestjs/common';
import { CreateEventActivityDto } from './dto/create-event-activity.dto';
import { UpdateEventActivityDto } from './dto/update-event-activity.dto';
import { PrismaService } from '../prisma/prisma.service';

@Injectable()
export class EventActivityService {
  constructor(private prisma: PrismaService) {}

 async create(createEventActivityDto: CreateEventActivityDto) {
    try {
      const eventActivity = await this.prisma.prismaClient.eventActivity.create({data: createEventActivityDto});
      return eventActivity.id;
    } catch (error) {
      throw new Error(error.message || `Failed to Create Event User`);
    }  }

  findAll() {
    return `This action returns all eventActivity`;
  }
 
  findOne(id: number) {
    return `This action returns a #${id} eventActivity`;
  }

  update(id: number, updateEventActivityDto: UpdateEventActivityDto) {
    return `This action updates a #${id} eventActivity`;
  }

  remove(id: number) {
    return `This action removes a #${id} eventActivity`;
  }
}
