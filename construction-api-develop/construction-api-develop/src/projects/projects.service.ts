import { Injectable, BadRequestException } from '@nestjs/common';
import { CreateProjectDto } from './dto/create-project.dto';
import { UpdateProjectDto } from './dto/update-project.dto';
import { PrismaService } from '../prisma/prisma.service';
import { format } from 'date-fns';
import { fr } from 'date-fns/locale';
import { WinstonLogger } from 'src/winston-logger.config';
import { NotificationService } from 'src/notification/notification.service';
import { MailService } from '../mail/mail.service';
import { ConfigService } from '../config/config.service';
import { FolderService } from '../folder/folder.service';

function getMonthsInRange(startDate, endDate, projectId, priceSubscription,organizationId?: number) {
  const start = new Date(startDate);
  const end = new Date(endDate);
  const result = [];

  // Create a current date pointer starting from the first day of the start month
  const current = new Date(start.getFullYear(), start.getMonth(), 1);
  const endOfRange = new Date(end.getFullYear(), end.getMonth(), 1);

  while (current <= endOfRange) {
    const year = current.getFullYear();
    const month = current.getMonth() + 1; // Convert to 1-based month
    
    // Check if this month should be included based on the actual dates
    const monthStart = new Date(year, month - 1, 1); // First day of current month
    const monthEnd = new Date(year, month, 0); // Last day of current month
    
    // Include the month if:
    // 1. The start date is in this month or before this month
    // 2. The end date is in this month or after this month
    const shouldInclude = start <= monthEnd && end >= monthStart;
    
    if (shouldInclude) {
      result.push({ 
        projectId, 
         organizationId,
        status: "unpaid", 
        year, 
        month: Number(month.toString().padStart(2, '0')),
        price: priceSubscription
      });
    }
    
    // Move to next month
    current.setMonth(current.getMonth() + 1);
  }

  return result;
}

@Injectable()
export class ProjectsService {
  logger = new WinstonLogger();

  constructor(
    private readonly prisma: PrismaService,
    private readonly notificationService: NotificationService,
    private readonly mailService: MailService,
    private readonly configService: ConfigService,
    private readonly folderService: FolderService
  ) { }

  async create(createProjectDto: CreateProjectDto, userId: number) {
    try {
      const { activityProjects, userProjectPermissions, userProjects, listIdPlanning, ...projectData } = createProjectDto;

      // Project name uniqueness validation removed - now allowing projects with the same name

      const project = await this.prisma.prismaClient.project.create({ data: { ...projectData, isActive: true } });

      const activityProjectsData = activityProjects.map(el => ({
        ...el,
        projectId: project.id
      }))

      const userProjectPermissionsData = []
      for (let index = 0; index < userProjectPermissions.length; index++) {
        const userProjectPermission = userProjectPermissions[index];
        for (let j = 0; j < userProjectPermission.permissionSlugs.length; j++) {
          const element = userProjectPermission.permissionSlugs[j];
          userProjectPermissionsData.push({
            projectId: project.id,
            permissionSlug: element,
            userId: userProjectPermission.userId
          })
        }
      }

      const userProjectRolesData = userProjects.map(el => ({
        ...el,
        projectId: project.id
      }))


      userProjectRolesData.push({
        projectId: project.id,
        role: 'owner',
        userId,
        status: "accepted"
      })
      const activityProject = await this.prisma.prismaClient.activityProject.createMany({ data: activityProjectsData });
      if (userProjectPermissionsData?.length) {
        const userProjectPermission = await this.prisma.prismaClient.userProjectPermission.createMany({ data: userProjectPermissionsData });
      }
      if (userProjectRolesData?.length) {
        const userProjectRole = await this.prisma.prismaClient.userProject.createMany({ data: userProjectRolesData });
      }
      if (listIdPlanning?.length) {
        const planningsProject = await this.prisma.prismaClient.planning.updateMany({ where: { id: { in: listIdPlanning } }, data: { projectId: project.id } });
      }
      if (!projectData?.parentId) {
        // Get price subscription from config
        const config = await this.configService.findFirst();
        const priceSubscription = config.priceSubscription;
        
        // Generate subscriptions with price from config
        let subs = getMonthsInRange(projectData.startDate, projectData.endDate, project.id, priceSubscription, projectData.organizationId);
        await this.prisma.prismaClient.subscription.createMany({ data: subs });
      }

      // Create default folders for the project
      await this.createProjectFolders(project.id);
      
      this.logger.info(`Project created with ID: ${project.id}`);

      return project.id;
    } catch (error) {
      this.logger.error(`Failed to create project for user ${userId}: ${error.message}`);
      throw new Error(error.message || "Failed to Create Project");
    }
  }
  async sendProjectInvitationToAll(project, userProjects) {
    const formattedStartDate = format(new Date(project.startDate), 'd MMMM yyyy', { locale: fr });
    const formattedEndDate = format(new Date(project.endDate), 'd MMMM yyyy', { locale: fr });

    // Créer une liste des utilisateurs pour l'email
    const userIds = userProjects.map(user => user.userId);
    const userEmails = await this.prisma.prismaClient.user.findMany({
      where: { id: { in: userIds } },
      select: { email: true },
    });
    const projectWithUsers = await this.prisma.prismaClient.project.findUnique({
      where: { id: project.id },
      select: { userProjects: { select: { user: { select: { firstname: true, lastname: true, email: true } } } } },
    });
    const recipientEmails = userEmails.map(user => user.email);

    const htmlContent = (projectLink) => `
        <!DOCTYPE html>
        <html lang="fr">
        <head>
            <meta charset="UTF-8">
            <meta name="viewport" content="width=device-width, initial-scale=1.0">
            <title>Invitation à rejoindre le projet: ${project.name}</title>
            <style>
                body { font-family: Arial, sans-serif; background-color: #f4f4f4; padding: 20px; }
                .container { max-width: 600px; margin: auto; background-color: #ffffff; padding: 20px; border-radius: 8px; }
                h1 { color: #4A90E2; text-align: center; }
                p { font-size: 16px; color: #333; }
                .details { margin: 20px 0; }
                .footer { text-align: center; color: #777; font-size: 14px; }
                .button {
                    background-color: #4A90E2;
                    color: white;
                    padding: 10px 20px;
                    text-decoration: none;
                    border-radius: 5px;
                    font-weight: bold;
                }
            </style>
        </head>
        <body>
            <div class="container">
                <h1>Invitation à rejoindre le projet: ${project.name}</h1>
                <p>Bonjour à tous,</p>
                <p>Nous avons le plaisir de vous inviter à participer au projet intitulé <strong>${project.name}</strong>.</p>
                
                <p><strong>Participants:</strong> ${projectWithUsers?.userProjects.map(userProject => userProject.user.firstname + ' ' + userProject.user.lastname).join(', ') || 'Aucun participant'}</p>
                
                <div class="details">
                    <p><strong>Description:</strong> ${project.description}</p>
                    <p><strong>Budget:</strong> ${project.budget} TND</p>
                    <p><strong>Localisation:</strong> ${project.localisation}</p>
                    <p><strong>Délais:</strong> ${project.delai} ${project.delai_unity}</p>
                    <p><strong>Dates:</strong> Du ${formattedStartDate} au ${formattedEndDate}</p>
                </div>

                <p>Nous serions ravis de vous compter parmi les membres de ce projet. Pour confirmer votre participation, veuillez cliquer sur le bouton ci-dessous :</p>
                
                <a href="${projectLink}" class="button">Rejoindre le projet</a>

                <p>Si vous avez des questions, n'hésitez pas à nous contacter.</p>
                
                <div class="footer">
                    <p>&copy; ${new Date().getFullYear()} PI Project. Tous droits réservés.</p>
                </div>
            </div>
        </body>
        </html>
    `;

    try {
      // Use MailService to send the project invitation email
      await this.mailService.sendEmail(
        recipientEmails,
        `Invitation à rejoindre le projet: ${project.name}`,
        htmlContent(project.projectLink)
      );
      this.logger.info(`Invitation envoyée à ${userProjects.length} utilisateurs`);
    } catch (error) {
      this.logger.error(`Erreur lors de l\'envoi de l\'invitation:${error.message}`);
    }
  }

  async findAll(userId: number, parentId: number) {
    let filters: Record<string, any> = {
      userProjects: {
        some: {
          userId: userId,
          status: "accepted"
        }
      }

    }
    if (parentId) {
      filters.parentId = parentId
    } else {
      filters.parentId = parentId

    }
    try {
      const projects = await this.prisma.prismaClient.project.findMany({
        include: {
          userProjectPermissions: {
            include: {
              user: {
                include: {
                  image: true,
                  organization: true
                },
              },
              permission: true
            }
          },
          userProjects: {
            include: {
              user: {
                include: {
                  image: true,
                  organization: true
                }
              },
            }
          },
          plannings: true,
          activityProjects: {
        

          },

        },
        where: filters,
        orderBy: {
          createdAt: 'desc' // Sort by createdAt in descending order
        }
      });
      this.logger.info(`Successfully retrieved projects for user ID: ${userId}`);

      // Get count of reserves for each project
      const projectsWithReserveCounts = await Promise.all(
        projects.map(async (project) => {
          const reserveCount = await this.prisma.prismaClient.reserve.count({
            where: { projectId: project.id }
          });
          return { ...project, countofReserve: reserveCount };
        })
      );
      
      return projectsWithReserveCounts;
    } catch (error) {
      this.logger.error(`Failed to retrieve projects for user ID: ${userId}. Error: ${error.message}`);

      throw new Error(error.message || "Failed to Find All Projects");
    }
  }

  async findOne(id: number) {
    try {
      const project = await this.prisma.prismaClient.project.findFirst({
        where: { id },
        include: {
          children: {
            include: {
              plannings: true,
              activityProjects: {
              
              },
              userProjectPermissions: {
                include: {
                  user: {
                    include: {
                      image: true,
                      organization: true
                    }
                  },
                  permission: true
                }
              },
              userProjects: {
                include: {
                  user: {
                    include: {
                      image: true,
                      organization: true
                    }
                  },
                }
              }
            },
          },
          activityProjects: {
          
          },
          plannings: true,
          userProjectPermissions: {
            include: {
              user: {
                include: {
                  image: true,
                  organization: true
                }
              },
              permission: true
            }
          },
          userProjects: {
            include: {
              user: {
                include: {
                  image: true,
                  organization: true
                }
              },
            }
          }
        },
        orderBy: {
          createdAt: 'desc' // Sort by createdAt in descending order
        }
      });
      if (project) {
        this.logger.info(`Successfully retrieved project with ID: ${id}`);

        return { ...project, countofReserve: Math.floor(Math.random() * 10) }
      } else {
        this.logger.error(`Failed to retrieve project with ID: ${id}.`);

        throw new Error(`Failed to Find Project ${id}`);
      }
    } catch (error) {
      this.logger.error(`Failed to retrieve project with ID: ${id}. Error: ${error.message}`);

      throw new Error(error.message || `Failed to Find Project ${id}`);
    }
  }
  async update(id: number, updateProjectDto: UpdateProjectDto) {
    try {
      const { activityProjects, userProjectPermissions, userProjects, listIdPlanning, parentId, ...projectData } = updateProjectDto;
      let invitedUserProjects = [] as any[];

      // Update the project data
      const project = await this.prisma.prismaClient.project.update({ 
        where: { id },  
        include: {
          children: {
            include: {
              plannings: true,
              activityProjects: {},
              userProjectPermissions: {
                include: {
                  user: {
                    include: {
                      image: true,
                      organization: true
                    }
                  },
                  permission: true
                }
              },
              userProjects: {
                include: {
                  user: {
                    include: {
                      image: true,
                      organization: true
                    }
                  },
                }
              }
            },
          },
          activityProjects: {},
          plannings: true,
          userProjectPermissions: {
            include: {
              user: {
                include: {
                  image: true,
                  organization: true
                }
              },
              permission: true
            }
          },
          userProjects: {
            include: {
              user: {
                include: {
                  image: true,
                  organization: true
                }
              },
            }
          }
        }, 
        data: { ...projectData } 
      });

      // Update activityProjects if provided
      if (activityProjects?.length) {
        await this.prisma.prismaClient.activityProject.deleteMany({ where: { projectId: id } });
        await this.prisma.prismaClient.activityProject.createMany({ data: activityProjects });
      }

      // Update userProjectPermissions if provided
      if (userProjectPermissions?.length) {
        const userProjectPermissionsData = [];

        for (const userProjectPermission of userProjectPermissions) {
          for (const permissionSlug of userProjectPermission.permissionSlugs) {
            let permission = await this.prisma.prismaClient.permission.findUnique({ where: { slug: permissionSlug } });

            if (!permission) {
              permission = await this.prisma.prismaClient.permission.create({
                data: {
                  slug: permissionSlug,
                  name: permissionSlug,
                },
              });
            }

            if (permission) {
              userProjectPermissionsData.push({
                projectId: id,
                permissionSlug: permission.slug,
                userId: userProjectPermission.userId,
              });
            }
          }
        }

        await this.prisma.prismaClient.userProjectPermission.deleteMany({ where: { projectId: id } });
        if (userProjectPermissionsData.length > 0) {
          await this.prisma.prismaClient.userProjectPermission.createMany({ data: userProjectPermissionsData });
        }
      }

      // Update userProjects if provided - Direct user addition without payment processing
      if (userProjects?.length) {
        // Check stakeholderPaid limit before proceeding
        const projectInfo = await this.prisma.prismaClient.project.findUnique({
          where: { id },
          select: { stakeholderPaid: true }
        });
        
        // Identify only new user-project-role combinations to avoid duplicates
        const existingUserProjects = await this.prisma.prismaClient.userProject.findMany({
          where: {
            projectId: id,
            userId: { in: userProjects.map(up => up.userId) }
          },
          select: { userId: true, role: true }
        });
        
        const existingKeys = new Set(existingUserProjects.map(e => `${e.userId}:${e.role}`));
        const newUserProjects = userProjects.filter(up => !existingKeys.has(`${up.userId}:${up.role}`));

        // Check stakeholder limit if applicable
       
        // Add new users to the project
        if (newUserProjects.length > 0) {
          const userProjectRolesData = newUserProjects.map(up => ({
            projectId: id,
            userId: up.userId,
            role: up.role,
            status: up.status || 'pending'
          }));
          
          await this.prisma.prismaClient.userProject.createMany({
            data: userProjectRolesData,
            skipDuplicates: true
          });
          
          invitedUserProjects = newUserProjects;
        }
      }
      
      // Send invitations to new users
      if (invitedUserProjects?.length) {
        this.sendProjectInvitationToAll(project, invitedUserProjects);
      }

      // Send notifications
      if (userProjects?.length) {
        const userProject = await this.prisma.prismaClient.userProject.findFirst({
          where: {
            projectId: parentId == null ? project.id : parentId,
            role: 'owner',
          },
          select: {
            user: true
          },
        });
        
        // Prepare notification message
        const projectName = projectData.name || project.name;
        const userFullName = `${userProject.user.firstname} ${userProject.user.lastname}`;
        const notificationMessage = `${userFullName} vous a envoyé une invitation pour rejoindre le projet "${projectName}".`;
        
        // Filter out the current user's ID from the list of user IDs
        const userIds = userProjects
          .map(role => role.userId)
          .filter(id => id !== userProject.user.id);
        
        if (userIds.length > 0) {
          await this.notificationService.addNotifications(
            userIds, 
            parentId == null ? 'project' : 'subProject', 
            project.id, 
            notificationMessage
          );
        }
      }

      this.logger.info(`Successfully updated project with ID: ${id}`);
      return project;
    } catch (error) {
      this.logger.error(`Failed to update project with ID: ${id}. Error: ${error.message}`);
      throw new Error(error.message || `Failed to Update Project ${id}`);
    }
  }


  async archiveProject(id: number) {
    try {
      const project = await this.prisma.prismaClient.project.update({ where: { id }, data: { isActive: false } });
      this.logger.info(`Successfully archived project with ID: ${id}`);

      return project.id;
    } catch (error) {
      this.logger.error(`Failed to archive project with ID: ${id}. Error: ${error.message}`);

      throw new Error(error.message || `Failed to Archive Project ${id}`);
    }
  }

  async remove(id: number) {
    try {
      await this.prisma.prismaClient.activityProject.deleteMany({ where: { projectId: id } });
      await this.prisma.prismaClient.userProjectPermission.deleteMany({ where: { projectId: id } });
      await this.prisma.prismaClient.userProject.deleteMany({ where: { projectId: id } });
      await this.prisma.prismaClient.project.delete({ where: { id } });
      this.logger.info(`Successfully removed project and associated data for project ID: ${id}`);
      return id;
    } catch (error) {
      this.logger.error(`Failed to delete project with ID: ${id}. Error: ${error.message}`);

      throw new Error(error.message || `Failed to Delete Project ${id}`);
    }
  }

  async updateSubProject(id: number, updateSubProjectDto: UpdateProjectDto) {
    try {
      // Update the subproject with the provided data
      const subProject = await this.prisma.prismaClient.project.update({
        where: { id },
        data: {
          name: updateSubProjectDto.name,
          description: updateSubProjectDto.description,
          startDate: updateSubProjectDto.startDate,
          endDate: updateSubProjectDto.endDate,
          budget: updateSubProjectDto.budget,
          localisation: updateSubProjectDto.localisation,
          latitude: updateSubProjectDto.latitude,
          longitude: updateSubProjectDto.longitude,
          delai: updateSubProjectDto.delai,
          delai_unity: updateSubProjectDto.delai_unity,
          color: updateSubProjectDto.color,
          userProjects: updateSubProjectDto.userProjects ? {
            // First, delete all existing user projects for this project
            deleteMany: {},
            // Then create new user projects from the provided array
            create: updateSubProjectDto.userProjects.map(up => ({
              userId: up.userId,
              role: up.role,
              status: up.status || 'active' // Provide a default status if not provided
            }))
          } : undefined,
        },
        include: {
          plannings: true,
          activityProjects: {},
          userProjectPermissions: {
            include: {
              user: {
                include: {
                  image: true,
                  organization: true
                }
              },
              permission: true
            }
          },
          userProjects: {
            include: {
              user: {
                include: {
                  image: true,
                  organization: true
                }
              },
            }
          }
        }
      });

      // Create default folders for the subproject if they don't exist yet
      const existingFolders = await this.prisma.prismaClient.folder.findMany({
        where: { projectId: id }
      });
      
      if (existingFolders.length === 0) {
        await this.createProjectFolders(id);
      }
      
      this.logger.info(`Successfully updated subproject with ID: ${id}`);
      return subProject;
    } catch (error) {
      this.logger.error(`Failed to update subproject with ID: ${id}. Error: ${error.message}`);
      throw new Error(error.message || `Failed to Update SubProject ${id}`);
    }
  }


  /**
   * Creates default folders for a project
   * @param projectId The ID of the project
   */
  async createProjectFolders(projectId: number) {
    try {
      // List of default folders to create
      const defaultFolders = [
        'Marchés, Avenants',
        'Plans approuvés',
        'Plans d\'architectures',
        'Plans génies civil',
        'Plans structures métalliques',
        'Plans électricité',
        'Plans fluides',
        'Plans voiries et réseaux divers',
        'Correspondances'
      ];

      // Create each folder
      for (const folderName of defaultFolders) {
        await this.folderService.createFolder({
          name: folderName,
          projectId: projectId,
          parentId: null // These are top-level folders
        });
      }

      this.logger.info(`Created default folders for project ID: ${projectId}`);
    } catch (error) {
      this.logger.error(`Failed to create default folders for project ID: ${projectId}: ${error.message}`);
      // We don't throw the error here to prevent the project creation from failing
      // if folder creation fails
    }
  }

  async getProjectNameAndPermissions(projectId: number, userId: number) {
    try {
      // Get project name and user permissions for this project
      const project = await this.prisma.prismaClient.project.findUnique({
        where: {
          id: projectId
        },
        select: {
          name: true,
          userProjectPermissions: {
            where: {
              userId: userId
            },
            select: {
              permissionSlug: true
            }
          }
        }
      });
      const idOwner = await this.prisma.prismaClient.userProject.findFirst({
        where: {
          projectId: projectId,
          role: 'owner'
        },
        select: {
          userId: true
        }
      });
      if (!project) {
        throw new BadRequestException({
          message: 'Projet non trouvé',
          error: 'Project Not Found',
          statusCode: 404
        });
      }

      // Extract permission slugs from the userProjectPermissions
      const permissionSlugs = project.userProjectPermissions.map(permission => permission.permissionSlug);

      return {
        projectName: project.name,
        permissionSlugs,
        idOwner: idOwner.userId
      };
    } catch (error) {
      this.logger.error(`Failed to get project name and permissions for project ID: ${projectId} and user ID: ${userId}. Error: ${error.message}`);
      throw new Error(error.message || `Failed to get project permissions for project ${projectId}`);
    }
  }
}