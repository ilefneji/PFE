import { Injectable, HttpException, HttpStatus } from '@nestjs/common';
import { CreateTaskDto } from './dto/create-task.dto';
import { UpdateTaskDto } from './dto/update-task.dto';
import { PrismaService } from 'src/prisma/prisma.service';
import { WinstonLogger } from 'src/winston-logger.config';

@Injectable()
export class TasksService {
  private readonly logger = new WinstonLogger();

  constructor(private prisma: PrismaService) {}

  async create(createTaskDto: CreateTaskDto) {
    try {
      const { taskControlIds, ...taskData } = createTaskDto;
      
      // Create task with proper relationship handling
      const task = await this.prisma.prismaClient.task.create({
        data: {
          ...taskData,
          // Only include taskControls if taskControlIds is provided and not empty
          ...(taskControlIds && taskControlIds.length > 0
            ? {
                taskControls: {
                  connect: taskControlIds.map(id => ({ id })),
                },
              }
            : {}),
        },
        include: { 
          taskControls: true,
          lot: true, // Include lot relationship
        },
      });
      
      this.logger.info('Task created successfully');
      return { status: 200, message: 'Tâche créée avec succès', data: task };
    } catch (error) {
      this.logger.error(`Failed to create task ${error.message}`);
      throw new HttpException('Échec de la création de la tâche', HttpStatus.BAD_REQUEST);
    }
  }

  async findAll() {
    try {
      const tasks = await this.prisma.prismaClient.task.findMany({
        include: { 
          taskControls: true,
          lot: true,
        },
      });
      this.logger.info('Tasks retrieved successfully');
      return { status: 200, message: 'Liste des tâches récupérée avec succès', data: tasks };
    } catch (error) {
      this.logger.error(`Failed to retrieve tasks ${error.message}`);
      throw new HttpException('Échec de la récupération des tâches', HttpStatus.BAD_REQUEST);
    }
  }

  async findOne(id: number) {
    try {
      const task = await this.prisma.prismaClient.task.findUnique({
        where: { id },
        include: {
          taskControls: true,
          lot: true,
        },
      });
      if (!task) {
        this.logger.warn(`Task with ID ${id} not found`,);
        throw new HttpException('Tâche non trouvée', HttpStatus.NOT_FOUND);
      }
      this.logger.info(`Task with ID ${id} retrieved successfully`);
      return { status: 200, message: 'Tâche récupérée avec succès', data: task };
    } catch (error) {
      this.logger.error(`Failed to retrieve task with ID ${id}`);
      throw new HttpException('Échec de la récupération de la tâche', HttpStatus.BAD_REQUEST);
    }
  }

  async update(id: number, updateTaskDto: UpdateTaskDto) {
    try {
      const { taskControlIds, ...taskData } = updateTaskDto;
      
      // Update task with proper relationship handling
      const task = await this.prisma.prismaClient.task.update({
        where: { id },
        data: {
          ...taskData,
          // Handle taskControls relationship only when taskControlIds is provided and non-empty
          ...(Array.isArray(taskControlIds) && taskControlIds.length > 0
            ? {
                taskControls: {
                  // Set to exactly these connections when non-empty
                  set: taskControlIds.map(id => ({ id })),
                },
              }
            : {}),
        },
        include: { 
          taskControls: true,
          lot: true,
        },
      });
      
      this.logger.info(`Task with ID ${id} updated successfully`);
      return { status: 200, message: 'Tâche mise à jour avec succès', data: task };
    } catch (error) {
      this.logger.error(`Failed to update task with ID ${id}: ${error.message}`);
      throw new HttpException('Échec de la mise à jour de la tâche', HttpStatus.BAD_REQUEST);
    }
  }

  async remove(id: number) {
    try {
      await this.prisma.prismaClient.taskControl.deleteMany({
        where: { taskId: id },
      });
      await this.prisma.prismaClient.task.delete({
        where: { id },
      });
      this.logger.info(`Task with ID ${id} deleted successfully`);
      return { status: 200, message: 'Tâche supprimée avec succès' };
    } catch (error) {
      this.logger.error(`Failed to delete task with ID ${id}`);
      throw new HttpException('Échec de la suppression de la tâche', HttpStatus.BAD_REQUEST);
    }
  }
}
