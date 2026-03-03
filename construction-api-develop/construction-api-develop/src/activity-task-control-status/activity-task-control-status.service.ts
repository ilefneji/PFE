import { Injectable, NotFoundException, HttpException, HttpStatus, Logger } from '@nestjs/common';
import { Prisma } from '@prisma/client';
import { CreateActivityTaskControlStatusDto } from './dto/create-activity-task-control-status.dto';
import { PrismaService } from 'src/prisma/prisma.service';
import { WinstonLogger } from 'src/winston-logger.config';

@Injectable()
export class ActivityTaskControlStatusService {
  private readonly logger = new WinstonLogger();

  constructor(private prisma: PrismaService) {}

  // Create a new ActivityTaskControlStatus entry
  async create(data: CreateActivityTaskControlStatusDto) {
    try {
      const newEntry = await this.prisma.prismaClient.activityTaskControlStatus.create({
        data: {
          activityId: data.activityId,
          taskControlId: data.taskControlId,
          status: data.status,
        },
      });
      this.logger.info('ActivityTaskControlStatus entry created successfully');
      return { status: 200, message: 'Entry created successfully', data: newEntry };
    } catch (error) {
      this.logger.error(`Failed to create entry: ${error.message}`);
      throw new HttpException('Failed to create entry', HttpStatus.BAD_REQUEST);
    }
  }

  // Find all ActivityTaskControlStatus entries
  async findAll() {
    try {
      const entries = await this.prisma.prismaClient.activityTaskControlStatus.findMany();
      this.logger.info('Fetched all ActivityTaskControlStatus entries successfully');
      return entries;
    } catch (error) {
      this.logger.error(`Failed to fetch entries: ${error.message}`);
      throw new HttpException('Failed to fetch entries', HttpStatus.INTERNAL_SERVER_ERROR);
    }
  }

  // Find a specific ActivityTaskControlStatus entry by ID
  async findOne(id: number) {
    try {
      const entry = await this.prisma.prismaClient.activityTaskControlStatus.findUnique({
        where: { id },
      });

      if (!entry) {
        this.logger.warn(`Entry with ID ${id} not found`);
        throw new NotFoundException(`Entry with ID ${id} not found`);
      }

      this.logger.info(`Fetched ActivityTaskControlStatus entry with ID ${id} successfully`);
      return entry;
    } catch (error) {
      this.logger.error(`Failed to fetch entry with ID ${id}: ${error.message}`);
      throw new HttpException('Failed to fetch entry', HttpStatus.INTERNAL_SERVER_ERROR);
    }
  }

  // Update a specific ActivityTaskControlStatus entry by ID
  async update(id: number, data: CreateActivityTaskControlStatusDto) {
    try {
      const updatedEntry = await this.prisma.prismaClient.activityTaskControlStatus.update({
        where: { id },
        data,
      });
      this.logger.info(`ActivityTaskControlStatus entry with ID ${id} updated successfully`);
      return { status: 200, message: 'Entry updated successfully', data: updatedEntry };
    } catch (error) {
      this.logger.error(`Failed to update entry with ID ${id}: ${error.message}`);
      throw new HttpException('Failed to update entry', HttpStatus.BAD_REQUEST);
    }
  }

  // Delete a specific ActivityTaskControlStatus entry by ID
  async remove(id: number) {
    try {
      const deletedEntry = await this.prisma.prismaClient.activityTaskControlStatus.delete({
        where: { id },
      });
      this.logger.info(`ActivityTaskControlStatus entry with ID ${id} deleted successfully`);
      return { status: 200, message: 'Entry deleted successfully', data: deletedEntry };
    } catch (error) {
      this.logger.error(`Failed to delete entry with ID ${id}: ${error.message}`);
      throw new HttpException('Failed to delete entry', HttpStatus.INTERNAL_SERVER_ERROR);
    }
  }
}
