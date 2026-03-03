import { Injectable } from '@nestjs/common';
import { CreateActivityProjectDto } from './dto/create-activity-project.dto';
import { UpdateActivityProjectDto } from './dto/update-activity-project.dto';
import { PrismaService } from '../prisma/prisma.service';

@Injectable()
export class ActivityProjectsService {
  constructor(private prisma: PrismaService) { }

  async create(createActivityProjectDto: CreateActivityProjectDto) {
    try {
      const activityProject = await this.prisma.prismaClient.activityProject.create({data: createActivityProjectDto});
      return activityProject.id;
    } catch (error) {
      throw new Error(error.message || "Failed to Create activity Project");
    }
  }

  async findAll() {
    try {
      const activityProjects = await this.prisma.prismaClient.activityProject.findMany();
      return activityProjects;
    } catch (error) {
      throw new Error(error.message || "Failed to All Activity Projects");
    }
  }

  async findOne(id: number) {
    try {
      const activityProject = await this.prisma.prismaClient.activityProject.findFirst({ where: { id } });
      if(activityProject) {
        return activityProject;
      } else {
        throw new Error( `Failed to Find Activity Project ${id}`);
      }
    } catch (error) {
      throw new Error(error.message || `Failed to Find Activity Project ${id}`);
    }
  }

  async update(id: number, updateActivityProjectDto: UpdateActivityProjectDto) {
    try {
      const activityProjectUpdated = await this.prisma.prismaClient.activityProject.update({ where: { id }, data: updateActivityProjectDto});
      return activityProjectUpdated.id;
    } catch (error) {
      throw new Error(error.message || `Failed to Update Activity Project ${id}`);
    }
  }

  async remove(id: number) {
    try {
      await this.prisma.prismaClient.activityProject.delete({ where: { id }});
      return id;
    } catch (error) {
      throw new Error(error.message || `Failed to delete Activity Project ${id}` );
    }
  }
}