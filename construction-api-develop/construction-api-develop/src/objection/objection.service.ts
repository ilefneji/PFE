import { Injectable, NotFoundException } from '@nestjs/common';
import { CreateObjectionDto } from './dto/create-objection.dto';
import { UpdateObjectionDto } from './dto/update-objection.dto';
import { PrismaService } from '../prisma/prisma.service';
import { NotificationService } from '../notification/notification.service';

@Injectable()
export class ObjectionService {
  constructor(
    private readonly prisma: PrismaService,
    private readonly notificationService: NotificationService
  ) {}

  async create(createObjectionDto: CreateObjectionDto) {
    const { objection, userId, pvId } = createObjectionDto;
    
    console.log(`Creating objection for PV ${pvId} by user ${userId}: ${objection}`);
    
    // Check if PV exists
    const pv = await this.prisma.prismaClient.pV.findUnique({
      where: { id: pvId },
      include: {
      
        pvUsers: {
          include: {
            user: true,
          },
        },
      },
    });
    
    if (!pv) {
      throw new NotFoundException(`PV with ID ${pvId} not found`);
    }
    
    console.log(`Found PV: ${pv.nom} with ${pv.pvUsers?.length || 0} users`);
    
    // Get user information for notification
    const user = await this.prisma.prismaClient.user.findUnique({
      where: { id: userId },
      select: {
        id: true,
        firstname: true,
        lastname: true,
      },
    });

    if (!user) {
      throw new NotFoundException(`User with ID ${userId} not found`);
    }
    
    console.log(`Found user: ${user.firstname} ${user.lastname}`);

    // Create the objection
    const createdObjection = await this.prisma.prismaClient.objectionList.create({
      data: {
        objection,
        user: {
          connect: { id: userId },
        },
        pv: {
          connect: { id: pvId },
        },
      },
      include: {
        user: {
          select: {
            id: true,
            firstname: true,
            lastname: true,
            email: true,
          },
        },
        pv: {
          select: {
            id: true,
            nom: true,
            zone: true,
            pvUsers: {
              include: {
                user: {
                  select: {
                    id: true,
                    firstname: true,
                    lastname: true,
                    email: true,
                  },
                },
              },
            },
          },
        },
      },
    });
    
    console.log(`Created objection with ID: ${createdObjection.id}`);
    
    try {
      // Extract all user IDs from the PV
      const userIds = pv.pvUsers.map(pvUser => pvUser.user.id);
      console.log(`Found ${userIds.length} users in PV: ${JSON.stringify(userIds)}`);
      
      // Remove the creator from the notification list to avoid self-notification
      const recipientUserIds = userIds.filter(id => id !== userId);
      console.log(`Sending notifications to ${recipientUserIds.length} users: ${JSON.stringify(recipientUserIds)}`);
      
      if (recipientUserIds.length > 0) {
        // Create a nice notification message
        const notificationMessage = `${user.firstname} ${user.lastname} a ajouté une objection au PV "${pv.nom}": "${objection}"`;
        console.log(`Notification message: ${notificationMessage}`);
     
        const result = await this.notificationService.addNotifications(
          recipientUserIds,
          'objection',
          createdObjection.id,
          notificationMessage,
          'pending',
          true,
          'Nouvelle Objection'
        );
        
        console.log(`Notification result: ${JSON.stringify(result)}`);

      } else {
        console.log('No recipients to notify');
      }
    } catch (error) {
      console.error('Error sending notifications:', error);
      // Don't throw the error, just log it to prevent objection creation from failing
    }
    
    return createdObjection;
  }

  async findAll() {
    return this.prisma.prismaClient.objectionList.findMany({
      include: {
        user: {
          select: {
            id: true,
            firstname: true,
            lastname: true,
            email: true,
          },
        },
        pv: {
          select: {
            id: true,
            nom: true,
            zone: true,
          },
        },
      },
      orderBy: {
        createdAt: 'desc',
      },
    });
  }

  async findOne(id: number) {
    const objection = await this.prisma.prismaClient.objectionList.findUnique({
      where: { id },
      include: {
        user: {
          select: {
            id: true,
            firstname: true,
            lastname: true,
            email: true,
          },
        },
        pv: {
          select: {
            id: true,
            nom: true,
            zone: true,
          },
        },
      },
    });

    if (!objection) {
      throw new NotFoundException(`Objection with ID ${id} not found`);
    }

    return objection;
  }

  async findByPV(pvId: number) {
    return this.prisma.prismaClient.objectionList.findMany({
      where: { pvId },
      include: {
        user: {
          select: {
            id: true,
            firstname: true,
            lastname: true,
            email: true,
          },
        },
      },
      orderBy: {
        createdAt: 'desc',
      },
    });   
  }

  async update(id: number, updateObjectionDto: UpdateObjectionDto) {
    const objection = await this.prisma.prismaClient.objectionList.findUnique({
      where: { id },
    });

    if (!objection) {
      throw new NotFoundException(`Objection with ID ${id} not found`);
    }

    return this.prisma.prismaClient.objectionList.update({
      where: { id },
      data: updateObjectionDto,
      include: {
        user: {
          select: {
            id: true,
            firstname: true,
            lastname: true,
            email: true,
          },
        },
        pv: {
          select: {
            id: true,
            nom: true,
            zone: true,
          },
        },
      },
    });
  }

  async remove(id: number) {
    const objection = await this.prisma.prismaClient.objectionList.findUnique({
      where: { id },
    });

    if (!objection) {
      throw new NotFoundException(`Objection with ID ${id} not found`);
    }

    return this.prisma.prismaClient.objectionList.delete({
      where: { id },
    });
  }
}
