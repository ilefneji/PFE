import { Injectable, NotFoundException, HttpException, HttpStatus } from '@nestjs/common';
import { PrismaService } from '../prisma/prisma.service';
import { CreateActivityDto } from './dto/create-activity.dto';
import { UpdateActivityDto } from './dto/update-activity.dto';
import { WinstonLogger } from 'src/winston-logger.config';
import { tr } from 'date-fns/locale';
import { NotificationService } from 'src/notification/notification.service';

@Injectable()
export class ActivitiesService {
  private readonly logger = new WinstonLogger();

  constructor(private readonly prisma: PrismaService, private readonly notificationService: NotificationService) { }

  async create(createActivityDto: CreateActivityDto) {
    try {
      const newActivity = await this.prisma.prismaClient.activity.create({
        data: {
          name: createActivityDto.name,
          description: createActivityDto.description,
          projectId: createActivityDto.projectId,
          delai: createActivityDto.delai,
          delai_unity: createActivityDto.delai_unity,
          documentation: createActivityDto.documentation,
          zone: createActivityDto.zone,
          taskControlsIds: createActivityDto.taskControlsIds,
        },
      });

      // Insert entries into the ActivityTaskControlStatus table
      await this.prisma.prismaClient.activityTaskControlStatus.createMany({
        data: createActivityDto.taskControlsIds.map((taskControlId) => ({
          activityId: newActivity.id,
          taskControlId,
          status: 'notTraited',
        })),
      });

      // Insert entries into the ActivityUser table
      if (createActivityDto.activityUsers && createActivityDto.activityUsers.length > 0) {
        await this.prisma.prismaClient.activityUser.createMany({
          data: createActivityDto.activityUsers.map((userId) => ({
            activityId: newActivity.id,
            userId,
          })),
        });
      }
      this.notificationService.addNotifications(createActivityDto.activityUsers.map(user => user), 'activity', newActivity.id, `Vous avez été invité à l'activité ${newActivity.name}`);

      this.logger.info('Activity created successfully');
      return { status: 200, message: 'Activity created successfully', data: newActivity };
    } catch (error) {
      this.logger.error(`Failed to create activity: ${error.message}`);
      throw new HttpException('Failed to create activity', HttpStatus.BAD_REQUEST);
    }
  }

  async findAll() {
    try {
      const activities = await this.prisma.prismaClient.activity.findMany({
        include: {
          defectActivities: true,
          eventItems: true,
          eventActivities: true,
          taskControls: true,
          activityUsers: {
            include: {
              user: {
                select: {
                  firstname: true,
                  lastname: true,
                  image: {
                    select: {
                      path: true,  // Only selecting the path from the image field
                    },
                  },
                },
              },
            },
          },
        },
      });

      this.logger.info('Fetched all activities successfully');
      return activities;
    } catch (error) {
      this.logger.error(`Failed to fetch activities: ${error.message}`);
      throw new HttpException('Failed to fetch activities', HttpStatus.INTERNAL_SERVER_ERROR);
    }
  }
  async findByProjectId(projectId: number) {
    try {
      const activities = await this.prisma.prismaClient.activity.findMany({
        where: { projectId: projectId },
        select: { id: true, name: true,projectId: true, zone: true, delai: true, delai_unity: true, description: true,


                 taskControls: {
                    include: {
                      taskControl: {
                        include: {
                          task: true, // Include task details
                        },
                      },
                    },
                  },

         },
      });

      if (!activities.length) {
        this.logger.info(`No activities found for project ID ${projectId}`);
        return [];
      }

      this.logger.info(`Fetched ${activities.length} activities for project ID ${projectId}`);
      return activities;
    } catch (error) {
      this.logger.error(`Failed to fetch activities for project ID ${projectId}: ${error.message}`);
      throw new HttpException('Failed to fetch activities', HttpStatus.INTERNAL_SERVER_ERROR);
    }
  }

  async findOne(id: number) {
    try {
      const activity = await this.prisma.prismaClient.activity.findUnique({
        where: { id },
        include: {
          project: true,
          defectActivities: true,
          eventItems: true,
          eventActivities: true,
        },
      });

      if (!activity) {
        this.logger.warn(`Activity with ID ${id} not found`);
        throw new NotFoundException(`Activity with ID ${id} not found`);
      }

      this.logger.info(`Fetched activity with ID ${id} successfully`);
      return activity;
    } catch (error) {
      this.logger.error(`Failed to fetch activity with ID ${id}: ${error.message}`);
      throw new HttpException('Failed to fetch activity', HttpStatus.INTERNAL_SERVER_ERROR);
    }
  }

  async update(id: number, updateActivityDto: UpdateActivityDto) {
    try {
      await this.findOne(id); // Ensure the activity exists

      const updatedActivity = await this.prisma.prismaClient.activity.update({
        where: { id },
        data: {
          name: updateActivityDto.name,
          description: updateActivityDto.description,
          projectId: updateActivityDto.projectId,
          delai: updateActivityDto.delai,
          delai_unity: updateActivityDto.delai_unity,
          documentation: updateActivityDto.documentation,
          zone: updateActivityDto.zone,
        },
      });

      // Update entries in the ActivityTaskControlStatus table if taskControlsIds are provided
      if (updateActivityDto.taskControlsIds && updateActivityDto.taskControlsIds.length > 0) {
        // First, delete existing task control statuses for this activity
        await this.prisma.prismaClient.activityTaskControlStatus.deleteMany({
          where: { activityId: id },
        });

        // Then, create new task control statuses
        await this.prisma.prismaClient.activityTaskControlStatus.createMany({
          data: updateActivityDto.taskControlsIds.map((taskControlId) => ({
            activityId: id,
            taskControlId,
            status: 'notTraited',
          })),
        });
      }

      // Update entries in the ActivityUser table if activityUsers are provided
      if (updateActivityDto.activityUsers && updateActivityDto.activityUsers.length > 0) {
        // First, delete existing activity users for this activity
        await this.prisma.prismaClient.activityUser.deleteMany({
          where: { activityId: id },
        });

        // Then, create new activity users
        await this.prisma.prismaClient.activityUser.createMany({
          data: updateActivityDto.activityUsers.map((userId) => ({
            activityId: id,
            userId,
          })),
        });

        // Send notifications to users about the updated activity
        this.notificationService.addNotifications(
          updateActivityDto.activityUsers.map(user => user),
          'activity',
          id,
          `L'activité ${updatedActivity.name} a été mise à jour et vous y êtes assigné(e)`
        );
      }

      this.logger.info(`Activity with ID ${id} updated successfully`);
      return { status: 200, message: 'Activity updated successfully', data: updatedActivity };
    } catch (error) {
      this.logger.error(`Failed to update activity with ID ${id}: ${error.message}`);
      throw new HttpException(error.message || `Failed to update activity ${error.message}`, HttpStatus.BAD_REQUEST);
    }
  }

  async remove(id: number) {
    try {
      await this.findOne(id); // Ensure the activity exists

      const deletedActivity = await this.prisma.prismaClient.activity.delete({
        where: { id },
      });

      this.logger.info(`Activity with ID ${id} deleted successfully`);
      return { status: 200, message: 'Activity deleted successfully', data: deletedActivity };
    } catch (error) {
      this.logger.error(`Failed to delete activity with ID ${id}: ${error.message}`);
      throw new HttpException('Failed to delete activity', HttpStatus.INTERNAL_SERVER_ERROR);
    }
  }
}
