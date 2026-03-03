import { Injectable, HttpException, HttpStatus } from '@nestjs/common';
import { CreateLotDto } from './dto/create-lot.dto';
import { UpdateLotDto } from './dto/update-lot.dto';
import { AffectTaskDto } from './dto/affect-task.dto';
import { AffectTasksDto } from './dto/affect-tasks.dto';
import { PrismaService } from 'src/prisma/prisma.service';
import { WinstonLogger } from 'src/winston-logger.config';

@Injectable()
export class LotsService {
  private readonly logger = new WinstonLogger();

  constructor(private prisma: PrismaService) {}

  async create(createLotDto: CreateLotDto) {
    try {
      const lot = await this.prisma.prismaClient.lot.create({
        data: createLotDto,
        include: { tasks: true },
      });
      
      this.logger.info('Lot created successfully');
      return { status: 200, message: 'Lot créé avec succès', data: lot };
    } catch (error) {
      this.logger.error(`Failed to create lot: ${error.message}`);
      throw new HttpException('Échec de la création du lot', HttpStatus.BAD_REQUEST);
    }
  }

  async findAll() {
    try {
      const lots = await this.prisma.prismaClient.lot.findMany({
        include: { tasks: true },
        orderBy: { createdAt: 'desc' },
      });
      this.logger.info('Lots retrieved successfully');
      return { status: 200, message: 'Liste des lots récupérée avec succès', data: lots };
    } catch (error) {
      this.logger.error(`Failed to retrieve lots: ${error.message}`);
      throw new HttpException('Échec de la récupération des lots', HttpStatus.BAD_REQUEST);
    }
  }

  async findOne(id: number) {
    try {
      const lot = await this.prisma.prismaClient.lot.findUnique({
        where: { id },
        include: { tasks: true },
      });
      if (!lot) {
        this.logger.warn(`Lot with ID ${id} not found`);
        throw new HttpException('Lot non trouvé', HttpStatus.NOT_FOUND);
      }
      this.logger.info(`Lot with ID ${id} retrieved successfully`);
      return { status: 200, message: 'Lot récupéré avec succès', data: lot };
    } catch (error) {
      this.logger.error(`Failed to retrieve lot with ID ${id}: ${error.message}`);
      throw new HttpException('Échec de la récupération du lot', HttpStatus.BAD_REQUEST);
    }
  }

  async findByProject(projectId: number) {
    try {
      const lots = await this.prisma.prismaClient.lot.findMany({
        where: { projectId },
        include: { tasks: true },
        orderBy: { createdAt: 'desc' },
      });
      this.logger.info(`Lots for project ${projectId} retrieved successfully`);
      return { status: 200, message: 'Lots du projet récupérés avec succès', data: lots };
    } catch (error) {
      this.logger.error(`Failed to retrieve lots for project ${projectId}: ${error.message}`);
      throw new HttpException('Échec de la récupération des lots du projet', HttpStatus.BAD_REQUEST);
    }
  }

  async update(id: number, updateLotDto: UpdateLotDto) {
    try {
      const lot = await this.prisma.prismaClient.lot.update({
        where: { id },
        data: updateLotDto,
        include: { tasks: true },
      });
      
      this.logger.info(`Lot with ID ${id} updated successfully`);
      return { status: 200, message: 'Lot mis à jour avec succès', data: lot };
    } catch (error) {
      this.logger.error(`Failed to update lot with ID ${id}: ${error.message}`);
      throw new HttpException('Échec de la mise à jour du lot', HttpStatus.BAD_REQUEST);
    }
  }

  async remove(id: number) {
    try {
      // First, update all tasks that belong to this lot to set lotId to null
      await this.prisma.prismaClient.task.updateMany({
        where: { lotId: id },
        data: { lotId: null },
      });

      // Then delete the lot
      await this.prisma.prismaClient.lot.delete({
        where: { id },
      });
      
      this.logger.info(`Lot with ID ${id} deleted successfully`);
      return { status: 200, message: 'Lot supprimé avec succès' };
    } catch (error) {
      this.logger.error(`Failed to delete lot with ID ${id}: ${error.message}`);
      throw new HttpException('Échec de la suppression du lot', HttpStatus.BAD_REQUEST);
    }
  }

  async affectTaskToLot(lotId: number, affectTaskDto: AffectTaskDto) {
    try {
      // Check if lot exists
      const lot = await this.prisma.prismaClient.lot.findUnique({
        where: { id: lotId },
      });

      if (!lot) {
        this.logger.warn(`Lot with ID ${lotId} not found`);
        throw new HttpException('Lot non trouvé', HttpStatus.NOT_FOUND);
      }

      // Check if task exists
      const task = await this.prisma.prismaClient.task.findUnique({
        where: { id: affectTaskDto.taskId },
      });

      if (!task) {
        this.logger.warn(`Task with ID ${affectTaskDto.taskId} not found`);
        throw new HttpException('Tâche non trouvée', HttpStatus.NOT_FOUND);
      }

      // Update task to associate it with the lot
      const updatedTask = await this.prisma.prismaClient.task.update({
        where: { id: affectTaskDto.taskId },
        data: { lotId },
        include: { lot: true },
      });

      this.logger.info(`Task ${affectTaskDto.taskId} affected to lot ${lotId} successfully`);
      return { 
        status: 200, 
        message: 'Tâche affectée au lot avec succès', 
        data: updatedTask 
      };
    } catch (error) {
      this.logger.error(`Failed to affect task to lot: ${error.message}`);
      throw new HttpException('Échec de l\'affectation de la tâche au lot', HttpStatus.BAD_REQUEST);
    }
  }

  async affectTasksToLot(lotId: number, affectTasksDto: AffectTasksDto) {
    try {
      // Check if lot exists
      const lot = await this.prisma.prismaClient.lot.findUnique({
        where: { id: lotId },
      });

      if (!lot) {
        this.logger.warn(`Lot with ID ${lotId} not found`);
        throw new HttpException('Lot non trouvé', HttpStatus.NOT_FOUND);
      }

      // Check if all tasks exist
      const tasksCount = await this.prisma.prismaClient.task.count({
        where: {
          id: { in: affectTasksDto.taskIds }
        }
      });

      if (tasksCount !== affectTasksDto.taskIds.length) {
        this.logger.warn(`Some tasks were not found`);
        throw new HttpException('Certaines tâches n\'ont pas été trouvées', HttpStatus.NOT_FOUND);
      }

      // First, remove all existing task associations from this lot
      await this.prisma.prismaClient.task.updateMany({
        where: { lotId },
        data: { lotId: null },
      });
      
      this.logger.info(`All existing tasks removed from lot ${lotId}`);

      // Then, update all new tasks to associate them with the lot
      await this.prisma.prismaClient.task.updateMany({
        where: { id: { in: affectTasksDto.taskIds } },
        data: { lotId },
      });

      // Fetch the updated lot with all tasks
      const updatedLot = await this.prisma.prismaClient.lot.findUnique({
        where: { id: lotId },
        include: { tasks: true },
      });

      this.logger.info(`${affectTasksDto.taskIds.length} tasks affected to lot ${lotId} successfully`);
      return { 
        status: 200, 
        message: 'Tâches affectées au lot avec succès', 
        data: updatedLot 
      };
    } catch (error) {
      this.logger.error(`Failed to affect tasks to lot: ${error.message}`);
      throw new HttpException('Échec de l\'affectation des tâches au lot', HttpStatus.BAD_REQUEST);
    }
  }

  async findTasksByLotId(lotId: number) {
    try {
      // Check if lot exists
      const lot = await this.prisma.prismaClient.lot.findUnique({
        where: { id: lotId },
      });

      if (!lot) {
        this.logger.warn(`Lot with ID ${lotId} not found`);
        throw new HttpException('Lot non trouvé', HttpStatus.NOT_FOUND);
      }

      // Find all tasks associated with this lot
      const tasks = await this.prisma.prismaClient.task.findMany({
        where: { lotId },
        include: { taskControls: true },
      });

      this.logger.info(`Tasks for lot ${lotId} retrieved successfully`);
      return { 
        status: 200, 
        message: 'Tâches du lot récupérées avec succès', 
        data: tasks 
      };
    } catch (error) {
      this.logger.error(`Failed to retrieve tasks for lot ${lotId}: ${error.message}`);
      throw new HttpException('Échec de la récupération des tâches du lot', HttpStatus.BAD_REQUEST);
    }
  }
}
