import { Injectable, NotFoundException } from '@nestjs/common';
import { PrismaService } from '../prisma/prisma.service';
import { CreateZoneDto } from './dto/create-zone.dto';
import { UpdateZoneDto } from './dto/update-zone.dto';

@Injectable()
export class ZoneService {
  constructor(private readonly prisma: PrismaService) {}

  async create(createZoneDto: CreateZoneDto) {
    return this.prisma.prismaClient.zone.create({
      data: createZoneDto,
      include: {
        project: true,
        file: true,
      },
    });
  }

  async findAll() {
    return this.prisma.prismaClient.zone.findMany({
      include: {
        project: true,
        file: true,
      },
    });
  }

  async findOne(id: number) {
    const zone = await this.prisma.prismaClient.zone.findUnique({
      where: { id },
      include: {
        project: true,
        file: true,
      },
    });

    if (!zone) {
      throw new NotFoundException(`Zone with ID ${id} not found`);
    }

    return zone;
  }

  async update(id: number, updateZoneDto: UpdateZoneDto) {
    try {
      return await this.prisma.prismaClient.zone.update({
        where: { id },
        data: updateZoneDto,
        include: {
          project: true,
          file: true,
        },
      });
    } catch (error) {
      throw new NotFoundException(`Zone with ID ${id} not found`);
    }
  }

  async remove(id: number) {
    try {
      return await this.prisma.prismaClient.zone.delete({
        where: { id },
      });
    } catch (error) {
      throw new NotFoundException(`Zone with ID ${id} not found`);
    }
  }

  async findByProject(projectId: number) {
    return this.prisma.prismaClient.zone.findMany({
      where: { projectId },
      include: {
        project: true,
        file: true,
      },
    
    });
  }
}
