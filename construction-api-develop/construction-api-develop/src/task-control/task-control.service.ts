import { Injectable, HttpException, HttpStatus } from '@nestjs/common';
import { CreateTaskControlDto } from './dto/create-task-control.dto';
import { UpdateTaskControlDto } from './dto/update-task-control.dto';
import { PrismaService } from 'src/prisma/prisma.service';
import { WinstonLogger } from 'src/winston-logger.config';

@Injectable()
export class TasksControlService {
  private readonly logger = new WinstonLogger();

  constructor(private readonly prisma: PrismaService) {}

  async create(createTaskControlDto: CreateTaskControlDto) {
    try {
      // Extract status from DTO if present
      const { status, ...taskControlData } = createTaskControlDto;
      
      // Ensure taskId is a number
      const taskId = typeof taskControlData.taskId === 'string' 
        ? parseInt(taskControlData.taskId, 10) 
        : taskControlData.taskId;
      
      const taskControl = await this.prisma.prismaClient.taskControl.create({
        data: {
          ...taskControlData,
          taskId: taskId
        },
      });
      
      this.logger.info('Task control created successfully');
      return { statusCode: 200, message: 'Contrôle de tâche créé avec succès', data: taskControl };
    } catch (error) {
      this.logger.error(`Failed to create task control: ${error.message}`);
      throw new HttpException(
        { statusCode: 400, message: 'Échec de la création du contrôle de tâche' },
        HttpStatus.BAD_REQUEST
      );
    }
  }

  async findAll() {
    try {
      const taskControls = await this.prisma.prismaClient.taskControl.findMany();
      this.logger.info('Task controls retrieved successfully');
      return { statusCode: 200, message: 'Liste des contrôles de tâches récupérée avec succès', data: taskControls };
    } catch (error) {
      this.logger.error(`Failed to retrieve tasks controls ${error.message}`);
      throw new HttpException(
        { statusCode: 400, message: 'Échec de la récupération des contrôles de tâches' },
        HttpStatus.BAD_REQUEST
      );
    }
  }

  async findOne(id: number) {
    try {
      const taskControl = await this.prisma.prismaClient.taskControl.findUnique({
        where: { id },
      });
      if (!taskControl) {
        this.logger.warn(`Task control with ID ${id} not found`);
        throw new HttpException(
          { statusCode: 404, message: 'Contrôle de tâche non trouvé' },
          HttpStatus.NOT_FOUND
        );
      }
      this.logger.info(`Task control with ID ${id} retrieved successfully `);
      return { statusCode: 200, message: 'Contrôle de tâche récupéré avec succès', data: taskControl };
    } catch (error) {
      this.logger.error(`Failed to retrieve task control with ID ${id}`, error.message,);
      throw new HttpException(
        { statusCode: 400, message: 'Échec de la récupération du contrôle de tâche' },
        HttpStatus.BAD_REQUEST
      );
    }
  }

  async update(id: number, updateTaskControlDto: UpdateTaskControlDto) {
    try {
      const taskControl = await this.prisma.prismaClient.taskControl.update({
        where: { id },
        data: updateTaskControlDto,
      });
      this.logger.info(`Task control with ID ${id} updated successfully`);
      return { statusCode: 200, message: 'Contrôle de tâche mis à jour avec succès', data: taskControl };
    } catch (error) {
      this.logger.error(`Failed to update task control with ID ${id}`, error.message,);
      throw new HttpException(
        { statusCode: 400, message: 'Échec de la mise à jour du contrôle de tâche ' + error.message },
        HttpStatus.BAD_REQUEST
      );
    }
  }

  async remove(id: number) {
    try {
      // First check if the task control exists
      const taskControl = await this.prisma.prismaClient.taskControl.findUnique({
        where: { id },
        include: {
          activities: true // Include related ActivityTaskControlStatus records
        }
      });

      if (!taskControl) {
        throw new HttpException(
          { statusCode: 404, message: 'Contrôle de tâche non trouvé' },
          HttpStatus.NOT_FOUND
        );
      }

      // Delete related ActivityTaskControlStatus records first
      if (taskControl.activities && taskControl.activities.length > 0) {
        await this.prisma.prismaClient.activityTaskControlStatus.deleteMany({
          where: {
            taskControlId: id
          }
        });
        this.logger.info(`Deleted ${taskControl.activities.length} related ActivityTaskControlStatus records`);
      }

      // Now delete the task control
      await this.prisma.prismaClient.taskControl.delete({
        where: { id },
      });
      
      this.logger.info(`Task control with ID ${id} deleted successfully`);
      return { statusCode: 200, message: 'Contrôle de tâche supprimé avec succès' };
    } catch (error) {
      this.logger.error(`Failed to delete task control with ID ${id}: ${error.message}`);
      throw new HttpException(
        { statusCode: 400, message: 'Échec de la suppression du contrôle de tâche: ' + error.message },
        HttpStatus.BAD_REQUEST
      );
    }
  }
}
