import { Injectable } from '@nestjs/common';
import { CreateEventDto } from './dto/create-event.dto';
import { UpdateEventDto } from './dto/update-event.dto';
import { PrismaService } from '../prisma/prisma.service';
import { format } from 'date-fns';
import { fr } from 'date-fns/locale';
import { NotificationService } from 'src/notification/notification.service';
import { MailService } from '../mail/mail.service';

@Injectable()
export class EventsService {
  constructor(
    private prisma: PrismaService, 
    private readonly notificationService: NotificationService,
    private readonly mailService: MailService
  ) { }

  async create(createEventDto: CreateEventDto) {
    try {
      const { eventUsers = [], eventSections = [], eventActivities = [], ...eventData } = createEventDto;
      const event = await this.prisma.prismaClient.event.create({ data: { ...eventData } });

      if (eventUsers.length > 0) {
        const eventUsersData = eventUsers.map(user => ({ ...user, eventId: event.id }));
        await this.prisma.prismaClient.eventUser.createMany({ data: eventUsersData });
      }

      if (eventActivities.length > 0) {
        const eventActivitiesData = eventActivities.map(activity => ({ ...activity, eventId: event.id }));
        await this.prisma.prismaClient.eventActivity.createMany({ data: eventActivitiesData });
      }

      if (eventSections.length > 0) {
        const eventSectionsData = eventSections.map(section => ({ ...section, eventId: event.id }));
        await this.prisma.prismaClient.eventSection.createMany({ data: eventSectionsData });
      }

      await this.sendEventInvitation(eventUsers, event);
      await this.notificationService.addNotifications(eventUsers.map(user => user.userId), 'event', event.id, `Vous avez été invité à l'événement ${event.name}`);
      return event.id;
      

    } catch (error) {
      throw new Error(error.message || 'Failed to create event');
    }
  }

  async sendEventInvitation(eventUsers, event) {
    try {
      // Check if eventUsers is not empty
      if (eventUsers.length === 0) {
        console.log('No event users to send invitation to.');
        return; // Do nothing if eventUsers is empty
      }
  
      const inviter = await this.prisma.prismaClient.user.findUnique({
        where: { id: event.userId },
        select: { firstname: true, lastname: true },
      });
  
      const inviterName = inviter ? `${inviter.firstname} ${inviter.lastname}` : "L'organisateur";
  
      const userIds = eventUsers.map(user => user.userId);
      const userEmails = await this.prisma.prismaClient.user.findMany({
        where: { id: { in: userIds } },
        select: { email: true },
      });
  
      const recipientEmails = userEmails.map(user => user.email);
  
      // Use the mail service to send the invitation
      await this.mailService.sendEventInvitation(recipientEmails, event, inviterName);
      console.log('Invitation email sent successfully.');
  
    } catch (error) {
      console.error('Error sending invitation email:', error);
      throw new Error('Failed to send event invitation');
    }
  }
  

  async findAll() {
    try {
      const events = await this.prisma.prismaClient.event.findMany({
        include: {
          eventUsers: {
            include: {
              user: true
            }
          },
eventActivities: {
  include: {
    activity: true
  }
},

          eventSections: {
            include: {
              eventItems: true
            }
          },
        },
        orderBy: {
          createdAt: 'desc' // Sort by createdAt in descending order
        }
      });
      return events;
    } catch (error) {
      throw new Error(error.message || `Failed to Find All Events`);
    }
  }

  async findOne(id: number) {
    try {
      // Fetch event data with relations
      const event = await this.prisma.prismaClient.event.findFirst({
        where: { id },
        include: {
          project: true, // Include project details
          eventActivities: {
            include: {
              activity: {
                include: {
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
              },
            },
          },
          eventUsers:{
            include :{
              user:true
            }
          }
        },
      });
  
      if (!event) {
        throw new Error(`Event with ID ${id} not found.`);
      }
  
      // Process data to structure activities with tasks and taskControls
      const activityMap = new Map<number, any>();
  
      event.eventActivities.forEach((eventActivity) => {
        const { activity } = eventActivity;
  
        if (!activityMap.has(activity.id)) {
          activityMap.set(activity.id, {
            activity: {
              id: activity.id,
              name: activity.name,
              description: activity.description,
              zone: activity.zone,
            },
            tasks: new Map<number, any>(),
            statusCounts: {
              notTraited: 0,
              conforme: 0,
              notConforme: 0,
            },
          });
        }
  
        const activityEntry = activityMap.get(activity.id);
  
        activity.taskControls.forEach((taskControlLink) => {
          const { taskControl } = taskControlLink;
          const { task } = taskControl;
  
          if (!activityEntry.tasks.has(task.id)) {
            activityEntry.tasks.set(task.id, {
              task: {
                id: task.id,
                name: task.name,
                description: task.description,
              },
              taskControls: [],
              taskControlCounts: {
                notTraited: 0,
                conforme: 0,
                notConforme: 0,
              },
            });
          }
  
          const taskEntry = activityEntry.tasks.get(task.id);
  
          // Add taskControl details
          taskEntry.taskControls.push({
            id: taskControl.id,
            name: taskControl.name,
            description: taskControl.description,
            status: taskControlLink.status,
            descriptionTaskControl: taskControlLink.description,
            evidencePath: taskControlLink.evidencePath,
            idTaskControlStatus: taskControlLink.id,
          });
  
          // Update taskControlCounts and activity statusCounts
          const status = taskControlLink.status;
          if (status === 'notTraited') {
            taskEntry.taskControlCounts.notTraited += 1;
            activityEntry.statusCounts.notTraited += 1;
          } else if (status === 'conforme') {
            taskEntry.taskControlCounts.conforme += 1;
            activityEntry.statusCounts.conforme += 1;
          } else if (status === 'notConforme') {
            taskEntry.taskControlCounts.notConforme += 1;
            activityEntry.statusCounts.notConforme += 1;
          }
        });
      });
  
      // Format the response
      const activities = [...activityMap.values()].map((activityEntry) => ({
        activity: activityEntry.activity,
        tasks: [...activityEntry.tasks.values()].map((taskEntry) => ({
          task: taskEntry.task,
          taskControls: taskEntry.taskControls,
          taskControlCounts: taskEntry.taskControlCounts,
        })),
        statusCounts: activityEntry.statusCounts,
      }));
  
      return {
        id: event.id,
        userId: event.userId,
        title: event.title,
        description: event.description,
        zone: event.zone,
        name: event.name,
        date: event.date,
        startHour: event.startHour,
        endHour: event.endHour,
        project: event.project ? { id: event.project.id, name: event.project.name } : null,
        eventUsers : event.eventUsers,
        activities,
      };
    } catch (error) {
      throw new Error(error.message || `Failed to process event with ID ${id}`);
    }
  }
  

  async update(id: number, updateEventDto: UpdateEventDto) {
    try {
      const { eventUsers = [], eventSections = [], eventActivities = [], ...eventData } = updateEventDto;

      // Update main event data
      const event = await this.prisma.prismaClient.event.update({
        where: { id: id },
        data: { ...eventData },
      });

      // Update eventUsers: clear existing users and add new ones
      if (eventUsers.length > 0) {
        await this.prisma.prismaClient.eventUser.deleteMany({ where: { id } });
        const eventUsersData = eventUsers.map(user => ({
          ...user,
          eventId: event.id,
        }));
        await this.prisma.prismaClient.eventUser.createMany({ data: eventUsersData });
      }

      // Update eventActivities: clear existing activities and add new ones
      if (eventActivities.length > 0) {
        await this.prisma.prismaClient.eventActivity.deleteMany({ where: { id } });
        const eventActivitiesData = eventActivities.map(activity => ({
          ...activity,
          eventId: event.id,
        }));
        await this.prisma.prismaClient.eventActivity.createMany({ data: eventActivitiesData });
      }

      // Update eventSections: clear existing sections and add new ones
      if (eventSections.length > 0) {
        await this.prisma.prismaClient.eventSection.deleteMany({ where: { id } });
        const eventSectionsData = eventSections.map(section => ({
          ...section,
          eventId: event.id,
        }));
        await this.prisma.prismaClient.eventSection.createMany({ data: eventSectionsData });
      }

      return event.id;

    } catch (error) {
      throw new Error(error.message || `Failed to update event`);
    }
  }


  async remove(id: number) {
    try {
      await this.prisma.prismaClient.eventUser.deleteMany({ where: { eventId: id } });
      await this.prisma.prismaClient.eventFile.deleteMany({ where: { eventId: id } });
      await this.prisma.prismaClient.eventSection.deleteMany({ where: { eventId: id } });
      await this.prisma.prismaClient.event.delete({ where: { id } });
      return id;
    } catch (error) {
      throw new Error(error.message || `Failed to Delete Event ${id}`);
    }
  }

  async findAllByProjectId(projectId: number) {
    try {
      const events = await this.prisma.prismaClient.event.findMany({
        where: {
          projectId,
        },
        include: {
          project: {
            select: {
              name: true, // Only return the project name
            },
          },
          eventUsers: {
            include: {
              user: true,
            },
          },
          eventSections: true,
        },
      });

      // Return 200 with an empty list if no events found
      return events;
    } catch (error) {
      throw new Error(error.message || `Failed to retrieve events for projectId ${projectId}`);
    }
  }

  async findAllByUserId(userId: number) {
    try {
      const events = await this.prisma.prismaClient.event.findMany({
        where: {
          userId,
        },
        include: {
          project: {
            select: {
              name: true, // Only return the project name
            },
          },
          eventUsers: {
            include: {
              user: true,
            },
          },
          eventSections: true,
        },
      });

      // Return 200 with an empty list if no events found
      return events;
    } catch (error) {
      throw new Error(error.message || `Failed to retrieve events for userId ${userId}`);
    }
  }


}