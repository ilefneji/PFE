import { Injectable } from '@nestjs/common';
import { CreateActivityFamilyDto } from './dto/create-activity-family.dto';
import { UpdateActivityFamilyDto } from './dto/update-activity-family.dto';
import { PrismaService } from '../prisma/prisma.service';
@Injectable()
export class ActivityFamiliesService {
  constructor(private prisma: PrismaService) {}

  async create(createActivityFamilyDto: CreateActivityFamilyDto) {
    try {
      const activityFamily = await this.prisma.prismaClient.activityFamily.create({data: createActivityFamilyDto});
      return activityFamily.id;
    } catch (error) {
      throw new Error(error.message || "Failed to Create activity Family");
    }
  }

  async findAll() {
    try {
      const activityFamilies = await this.prisma.prismaClient.activityFamily.findMany();
      return activityFamilies;
    } catch (error) {
      throw new Error(error.message ||  "Failed to All Activity Families");
    }
  }

  async findOne(id: number) {
    try {
      const activityFamily = await this.prisma.prismaClient.activityFamily.findFirst({ where: { id } });
      if(activityFamily) {
        return activityFamily;
      } else {
        throw new Error(`Failed to Find activity Family ${id}`);
      }
    } catch (error) {
      throw new Error(error.message || `Failed to Find activity Family ${id}`);
    }
  }

  async update(id: number, updateActivityFamilyDto: UpdateActivityFamilyDto) {
    try {
      const activityFamily = await this.prisma.prismaClient.activityFamily.update({ where: { id }, data: updateActivityFamilyDto});
      return activityFamily.id;
    } catch (error) {
      throw new Error(error.message || `Failed to Update Activity Family ${id}`);
    }
  }

  async remove(id: number) {
    try {
       await this.prisma.prismaClient.activityFamily.delete({ where: { id }});
       return id;
    } catch (error) {
      throw new Error(error.message || `Failed to delete Activity Family ${id}`);
    }
  }
}