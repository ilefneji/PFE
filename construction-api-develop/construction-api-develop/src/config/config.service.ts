import { Injectable, NotFoundException } from '@nestjs/common';
import { PrismaService } from '../prisma/prisma.service';
import { CreateConfigDto } from './dto/create-config.dto';
import { UpdateConfigDto } from './dto/update-config.dto';

@Injectable()
export class ConfigService {
  constructor(private prisma: PrismaService) {}

  async create(createConfigDto: CreateConfigDto) {
    return this.prisma.prismaClient.config.create({
      data: {
        priceSubscription: createConfigDto.priceSubscription || 10,
      },
    });
  }

  async findAll() {
    return this.prisma.prismaClient.config.findMany();
  }

  async findOne(id: number) {
    const config = await this.prisma.prismaClient.config.findUnique({
      where: { id },
    });

    if (!config) {
      throw new NotFoundException(`Config with ID ${id} not found`);
    }

    return config;
  }

  async findFirst() {
    const config = await this.prisma.prismaClient.config.findFirst();
    
    if (!config) {
      // Create default config if none exists
      return this.create({ priceSubscription: 10 });
    }
    
    return config;
  }

  async update(id: number, updateConfigDto: UpdateConfigDto) {
    // Check if config exists
    await this.findOne(id);
    
    return this.prisma.prismaClient.config.update({
      where: { id },
      data: updateConfigDto,
    });
  }

  async remove(id: number) {
    // Check if config exists
    await this.findOne(id);
    
    return this.prisma.prismaClient.config.delete({
      where: { id },
    });
  }
}
