import { Injectable, NotFoundException } from '@nestjs/common';
import { CreateReserveDto } from './dto/create-reserve.dto';
import { UpdateReserveDto } from './dto/update-reserve.dto';
import { CreateObjectionDto } from './dto/create-objection.dto';
import { PrismaService } from 'src/prisma/prisma.service';
import { NotificationService } from 'src/notification/notification.service';


@Injectable()
export class ReserveService {
  constructor(
    private readonly prisma: PrismaService,
    private readonly notificationService: NotificationService
  ) {}

  async create(createReserveDto: CreateReserveDto) {
    const { markers, ...reserveData } = createReserveDto;
    
    const formattedData = {
      ...reserveData,
      projectId: reserveData.projectId,
      localisation: reserveData.localisation || null,
      images: reserveData.images.map(img => img.toString()),
      idFilePlan: reserveData.idFilePlan,
    };

    // Create the reserve with the formatted data
    return this.prisma.prismaClient.reserve.create({
      data: {
        nom: formattedData.nom,
        localisation: formattedData.localisation,
        projectId: formattedData.projectId,
        userId: formattedData.userId,
        declaration: formattedData.declaration,
        priority: formattedData.priority,
        images: formattedData.images,
        idFilePlan: formattedData.idFilePlan,
        markers: {
          create: markers.map(marker => ({
            pageNumber: marker.pageNumber,
            positionX: marker.positionX,
            positionY: marker.positionY
          })),
        },
      },
      include: {
        markers: true,
      },
    });
  }

  async findAll() {
    return this.prisma.prismaClient.reserve.findMany({
      include: {
        markers: true,
        user: {
          select: {
            id: true,
            firstname: true,
            lastname: true,
            email: true,
            function: true,
            image: {
              select: {
                path: true
              }
            }
          }
        }
      },
    });
  }

  async findByProject(projectId: number) {
    const reserves = await this.prisma.prismaClient.reserve.findMany({
      where: { projectId },
      include: {
        markers: true,
        user: {
          select: {
            id: true,
            firstname: true,
            lastname: true,
            email: true,
            function: true,
            image: {
              select: {
                path: true
              }
            }
          }
        },
        filePlan: {
          select: {
            id: true,
            path: true,
            name: true
          }
        }
      }
    });

    // Transform image IDs to paths for all reserves
    const reservesWithPaths = await Promise.all(
      reserves.map(async (reserve) => {
        const imageIds = reserve.images.map(id => parseInt(id, 10));
        const files = await this.prisma.prismaClient.file.findMany({
          where: {
            id: {
              in: imageIds
            }
          },
          select: {
            id: true,
            path: true
          }
        });

        // Create a map of id to path for quick lookup
        const pathMap = new Map(files.map(file => [file.id.toString(), file.path]));

        return {
          ...reserve,
          images: reserve.images.map(id => pathMap.get(id) || id)
        };
      })
    );

    return reservesWithPaths;
  }

  async findOne(id: number) {
    return this.prisma.prismaClient.reserve.findUnique({
      where: { id },
      include: {
        markers: true,
      },
    });
  }

  async update(id: number, updateReserveDto: UpdateReserveDto) {
    const { markers, ...reserveData } = updateReserveDto;

    const formattedData = {
      ...reserveData,
      projectId: reserveData.projectId,
      localisation: reserveData.localisation || null,
      images: reserveData.images?.map(img => img.toString()),
      idFilePlan: reserveData.idFilePlan,
    };

    // First delete existing markers
    await this.prisma.prismaClient.marker.deleteMany({
      where: { reserveId: id },
    });

    // Then update reserve and create new markers
    return this.prisma.prismaClient.reserve.update({
      where: { id },
      data: {
        nom: formattedData.nom,
        localisation: formattedData.localisation,
        projectId: formattedData.projectId,
        userId: formattedData.userId,
        declaration: formattedData.declaration,
        priority: formattedData.priority,
        images: formattedData.images,
        idFilePlan: formattedData.idFilePlan,
        markers: markers ? {
          create: markers.map(marker => ({
            pageNumber: marker.pageNumber,
            positionX: marker.positionX,
            positionY: marker.positionY
          })),
        } : undefined,
      },
      include: {
        markers: true,
      },
    });
  }

  async remove(id: number) {
    // First delete related markers
    await this.prisma.prismaClient.marker.deleteMany({
      where: { reserveId: id },
    });

    // Then delete the reserve
    return this.prisma.prismaClient.reserve.delete({
      where: { id },
    });
  }

  async addObjection(createObjectionDto: CreateObjectionDto) {
    const { objection, userId, pvId } = createObjectionDto;
    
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
          },
        },
      },
    });
    
    try {
      // Extract all user IDs from the PV
      const userIds = pv.pvUsers.map(pvUser => pvUser.user.id);
      
      // Remove the creator from the notification list to avoid self-notification
      const recipientUserIds = userIds.filter(id => id !== userId);
      
      if (recipientUserIds.length > 0) {
        // Create a nice notification message
        const notificationMessage = `${user.firstname} ${user.lastname} a ajouté une objection au PV "${pv.nom}": "${objection}"`;
        
        // Send notifications to all users in the PV except the creator
        await this.notificationService.addNotifications(
          recipientUserIds,
          'objection',
          createdObjection.id,
          notificationMessage,
          'pending',
          true,
          'Nouvelle Objection'
        );
      }
    } catch (error) {
      console.error('Error sending notifications:', error);
      // Don't throw the error, just log it to prevent objection creation from failing
    }
    
    return createdObjection;
  }

  async getObjectionsByPV(pvId: number) {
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

  /**
   * Get all documents (images) from reserves by project ID for gallery use
   * @param projectId The project ID to filter reserves by
   * @returns Array of document objects with id, path, name, and related reserve information
   */
  async getDocumentsByProjectId(projectId: number) {
    // Get all reserves for the project
    const reserves = await this.prisma.prismaClient.reserve.findMany({
      where: { projectId },
      select: {
        id: true,
        nom: true,
        images: true,
        createdAt: true,
        projectId: true,
        user: {
          select: {
            id: true,
            firstname: true,
            lastname: true,
          }
        }
      }
    });

    // Extract all image IDs from all reserves
    const allImageIds = reserves.flatMap(reserve => 
      reserve.images.map(id => parseInt(id, 10))
    ).filter(id => !isNaN(id));

    // Fetch all file information for these images
    const files = await this.prisma.prismaClient.file.findMany({
      where: {
        id: {
          in: allImageIds
        }
      },
      select: {
        id: true,
        path: true,
        name: true,
        createdAt: true,
        updatedAt: true
      }
    });

    // Create a map for quick file lookup
    const fileMap = new Map(files.map(file => [file.id, file]));

    // Create gallery items with reserve context
    const galleryItems = [];
    
    reserves.forEach(reserve => {
      reserve.images.forEach(imageId => {
        const id = parseInt(imageId, 10);
        const file = fileMap.get(id);
        
        if (file) {
          galleryItems.push({
            id: file.id,
            path: file.path,
            name: file.name,
            createdAt: file.createdAt,
            updatedAt: file.updatedAt,
            reserve: {
              id: reserve.id,
              nom: reserve.nom,
              createdAt: reserve.createdAt,
              projectId: reserve.projectId,
              user: reserve.user
            }
          });
        }
      });
    });

    // Sort by creation date, newest first
    return galleryItems.sort((a, b) => 
      new Date(b.createdAt).getTime() - new Date(a.createdAt).getTime()
    );
  }

  /**
   * Get all documents (images) from reserves by parent project ID and all its child projects for gallery use
   * @param parentProjectId The parent project ID to filter reserves by
   * @returns Array of document objects with id, path, name, and related reserve information
   */
  async getDocumentsByParentProjectId(parentProjectId: number) {
    // Get the parent project and all its child projects
    const projects = await this.prisma.prismaClient.project.findMany({
      where: {
        OR: [
          { id: parentProjectId },
          { parentId: parentProjectId }
        ]
      },
      select: {
        id: true
      }
    });
    
    // Extract all project IDs
    const projectIds = projects.map(project => project.id);
    
    // Get all reserves for these projects
    const reserves = await this.prisma.prismaClient.reserve.findMany({
      where: { 
        projectId: {
          in: projectIds
        } 
      },
      select: {
        id: true,
        nom: true,
        images: true,
        createdAt: true,
        projectId: true,
        user: {
          select: {
            id: true,
            firstname: true,
            lastname: true,
          }
        }
      }
    });

    // Extract all image IDs from all reserves
    const allImageIds = reserves.flatMap(reserve => 
      reserve.images.map(id => parseInt(id, 10))
    ).filter(id => !isNaN(id));

    // Fetch all file information for these images
    const files = await this.prisma.prismaClient.file.findMany({
      where: {
        id: {
          in: allImageIds
        }
      },
      select: {
        id: true,
        path: true,
        name: true,
        createdAt: true,
        updatedAt: true
      }
    });

    // Create a map for quick file lookup
    const fileMap = new Map(files.map(file => [file.id, file]));

    // Create gallery items with reserve context
    const galleryItems = [];
    
    reserves.forEach(reserve => {
      reserve.images.forEach(imageId => {
        const id = parseInt(imageId, 10);
        const file = fileMap.get(id);
        
        if (file) {
          galleryItems.push({
            id: file.id,
            path: file.path,
            name: file.name,
            createdAt: file.createdAt,
            updatedAt: file.updatedAt,
            reserve: {
              id: reserve.id,
              nom: reserve.nom,
              createdAt: reserve.createdAt,
              projectId: reserve.projectId,
              user: reserve.user
            }
          });
        }
      });
    });

    // Sort by creation date, newest first
    return galleryItems.sort((a, b) => 
      new Date(b.createdAt).getTime() - new Date(a.createdAt).getTime()
    );
  }
}
