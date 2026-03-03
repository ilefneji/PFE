import { Injectable } from '@nestjs/common';
import { CreatePlanningDto } from './dto/create-planning.dto';
import { UpdatePlanningDto } from './dto/update-planning.dto';
import { PrismaService } from '../prisma/prisma.service';

@Injectable()
export class PlanningsService {
  constructor(private prisma: PrismaService) {}

  async create(createPlanningDto: CreatePlanningDto) {
    try {
      const planning = await this.prisma.prismaClient.planning.create({data: createPlanningDto});
      return planning.id;
    } catch (error) {
      throw new Error(error.message || `Failed to Create Planning`);
    }
  }

  async findAll() {
    try {
      const plannings = await this.prisma.prismaClient.planning.findMany({
        include: {
          file: true,
        }
      });
      return plannings;
    } catch (error) {
      throw new Error(error.message || `Failed to Find All Plannings`);
    }
  }

  async findOne(id: number) {
    try {
      const planning = await this.prisma.prismaClient.planning.findFirst({ where: { id }, include: { file: true }});
      if(planning) {
        return planning;
      } else {
        throw new Error(`Failed to Find Planning ${id}`);
      }
    } catch (error) {
      throw new Error(error.message || `Failed to Find Planning ${id}`);
    }
  }

  async update(id: number, updatePlanningDto: UpdatePlanningDto) {
    try {
      const planning = await this.prisma.prismaClient.planning.update({ where: { id }, data: updatePlanningDto});
      return planning.id;
    } catch (error) {
      throw new Error(error.message || `Failed to Update Planning ${id}`);
    }
  }

  async remove(id: number) {
    try {
      await this.prisma.prismaClient.planning.delete({ where: { id }});
      return id;
    } catch (error) {
      throw new Error(error.message || `Failed to delete Planning ${id}`);
    }
  }
}
