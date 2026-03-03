import { Injectable } from '@nestjs/common';
import { PrismaService } from '../prisma/prisma.service';
import { CreateActivityUserDto } from './dto/create-activity-user.dto';
import { UpdateActivityUserDto } from './dto/update-activity-user.dto';

@Injectable()
export class ActivityUserService {
  constructor(private prisma: PrismaService) {}

  // Create a new ActivityUser
  async create(createActivityUserDto: CreateActivityUserDto) {
    return this.prisma.prismaClient.activityUser.create({
      data: createActivityUserDto,
    });
  }

  // Get all ActivityUsers
  async findAll() {
    return this.prisma.prismaClient.activityUser.findMany(
      {
        include : {
          user:true
        }
      }
    );
  }

  // Get a single ActivityUser by ID
  async findOne(id: number) {
    return this.prisma.prismaClient.activityUser.findUnique({
      where: { id },
      
        include : {
          user:true
        }
      
    });
  }

  // Update an ActivityUser by ID
  async update(id: number, updateActivityUserDto: UpdateActivityUserDto) {
    return this.prisma.prismaClient.activityUser.update({
      where: { id },
      data: updateActivityUserDto,
    });
  }

  // Delete an ActivityUser by ID
  async remove(id: number){
    return this.prisma.prismaClient.activityUser.delete({
      where: { id },
    });
  }
}
