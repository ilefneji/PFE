import { BadRequestException, Injectable, NotFoundException } from '@nestjs/common';
import { PrismaService } from '../prisma/prisma.service';
import path, { join } from 'path';
import { existsSync, readFileSync } from 'fs';
import PDFDocument from 'pdfkit';
import { CreatePvDto } from './dto/create-pv.dto';
import { UpdateApprovalDto } from './dto/update-approval.dto';
import { AddUserToPVDto } from './dto/add-user-to-pv.dto';
import * as pdf from 'html-pdf-node';
import { Response } from 'express';
import { WinstonLogger } from 'src/winston-logger.config';
import { NotificationService } from 'src/notification/notification.service';
import { MailService } from '../mail/mail.service';

@Injectable()
export class PVService {
  logger = new WinstonLogger();

  constructor(
    private readonly prisma: PrismaService, 
    private readonly notificationService: NotificationService,
    private readonly mailService: MailService
  ) {}

 
  async createPV(data: CreatePvDto) {
    const { nom, zone, eventId, parcourir, userStatut, projectId, comment } = data;
  
    // Step 1: Create the PV
    const createdPV = await this.prisma.prismaClient.pV.create({
      data: {
        nom,
        zone,
        eventId, // Direct assignment of eventId
        projectId, // Direct assignment of projectId
        comment, // Add the comment field
        pvUsers: {
          create: userStatut?.map(({ id, status }) => ({
            user: { connect: { id } },  // Connect the user by their userId
            statut: status || 'absent',  // Default to 'absent' if no status provided
          })) || [],
        },
      },
    });
  
    // Step 2: Update ActivityTaskControlStatus for each task in parallel
    const updatePromises = parcourir.map((task) => {
      const { id, status, preuvePath, description } = task;
  
      // Perform update for each task
      return this.prisma.prismaClient.activityTaskControlStatus.update({
        where: { id },
        data: {
          status,
          evidencePath: preuvePath || null,
          description: description || null,
        },
      }).catch((error) => {
        // Handle errors for individual tasks without stopping the flow
        console.error(`Failed to update task with ID ${id}:`, error.message);
        return { id, error: error.message }; // Return the error info
      });
    });
  
    // Wait for all update operations to complete in parallel
    const updateResults = await Promise.all(updatePromises);
  
    this.notificationService.addNotifications(userStatut.map(user => user.id), 'pv', createdPV.id, `PV ${createdPV.nom} a été créé , veuillez voir le pdf pour plus de details`);
    // Return the created PV and results of task updates
    return {
      createdPV,
      updates: updateResults,
      message: 'PV created and tasks updated (partial or full success).',
    };
  }
  

  // Get all PVs
  async getAllPVs() {
    return this.prisma.prismaClient.pV.findMany({
      include: {
        pvUsers: {
          include: {
            user: true,
          },
        },
        event: true,
      },
      orderBy: {
        createdAt: 'desc' // Sort by createdAt in descending order
      }
    });
  }
  async getAllPVsByUserId(userId: number) {
    // Fetch all PVs where the user is associated with the PV
    const pvs = await this.prisma.prismaClient.pV.findMany({
      where: {
        pvUsers: {
          some: {
            userId: userId,
          },
        },
      },
      include: {
        pvUsers: {
          include: {
            user: true, // Include user details
          },
        },
        event: true, // Include event details
        objections: {
          orderBy:{
            createdAt: 'desc', // Sort by createdAt in descending order
          },
          include: {
          
            user: {
              select: {
                id: true,
                firstname: true,
                lastname: true,
                image: true,
                imageId: true
              }
            }
          },
         
        }
      },
      orderBy: {
        createdAt: 'desc', // Sort by createdAt in descending order
      },
    });
  
    if (!pvs || pvs.length === 0) {
      return []; // Return an empty array instead of throwing an exception
    }
  
    return pvs;
  }
  
  async getAllPVsByEventId(eventId: number) {
    // Fetch all PVs where the user is associated with the PV
    const pvs = await this.prisma.prismaClient.pV.findMany({
      where: {
        eventId: eventId
      },
      include: {
        pvUsers: {
          include: {
            user: true, // Include user details
          },
        },
        event: true, // Include event details
        objections: {
          orderBy:{
            createdAt: 'desc', // Sort by createdAt in descending order
          },
          include: {
          
            user: {
              select: {
                id: true,
                firstname: true,
                lastname: true,
                image: true,
                imageId: true
              }
            }
          }
        }
      },
      
      orderBy: {
        createdAt: 'desc', // Sort by createdAt in descending order
      },
    });
  
    if (!pvs || pvs.length === 0) {
      return []; // Return an empty array instead of throwing an exception
    }
  
    return pvs;
  }
  
  async getAllPVsByProjectId(projectId: number) {
    // Fetch all PVs associated with events of the specified project
    const pvs = await this.prisma.prismaClient.pV.findMany({
      where: {
        projectId: projectId
      },
      include: {
        pvUsers: {
          include: {
            user: true, // Include user details
          },
        },
        event: true, // Include event details
        objections: {
          orderBy:{
            createdAt: 'desc', // Sort by createdAt in descending order
          },
          include: {
            user: {
              select: {
                id: true,
                firstname: true,
                lastname: true,
                image: true,
                imageId: true
              }
            }
          }
        }
      },
      orderBy: {
        createdAt: 'desc', // Sort by createdAt in descending order
      },
    });
    
    this.logger.info(`Found ${pvs.length} PVs for project ID ${projectId}`);
    
    return pvs;
  }

  // Get a single PV by ID
  async getPVById(id: number) {
    const pv = await this.prisma.prismaClient.pV.findUnique({
      where: { id },
      include: {
        pvUsers: {
          include: {
            user: true, // Include user details
          },
        },
        event: true, // Include event details
        objections: {
          orderBy:{
            createdAt: 'desc', // Sort by createdAt in descending order
          },
          include: {
            user: {
              select: {
                id: true,
                firstname: true,
                lastname: true,
                image: true,
                imageId: true
              }
            }
          }
        }
      },
    });
    if (!pv) throw new NotFoundException(`PV with ID ${id} not found`);
    return pv;
  }

  // Add a user to a PV
  async addUserToPV(pvId: number, dto: AddUserToPVDto) {
    const { userId, approved } = dto;
    return this.prisma.prismaClient.pVUser.create({
      data: {
        pvId,
        userId,
        approved,
      },
    });
  }

  async updateApproval(pvUserId: number, pvid: number, dto: UpdateApprovalDto) {
    const { approved } = dto;
  
    // Find the specific PVUser entry based on both userId and pvId
    const pvUser = await this.prisma.prismaClient.pVUser.findFirst({
      where: {
        userId: pvUserId,
        pvId: pvid,
      },
    });
  
    if (!pvUser) {
      throw new Error('PVUser not found');
    }
    this.createAndSendPdf(pvid);
    return this.prisma.prismaClient.pVUser.update({
      where: {
        id: pvUser.id,  // Use the found id to update the user
      },
      data: { approved },
    });
  }
  
  
  

  // Delete a PV
  async deletePV(id: number) {
    const pv = await this.prisma.prismaClient.pV.findUnique({ where: { id } });
    if (!pv) throw new NotFoundException(`PV with ID ${id} not found`);
    return this.prisma.prismaClient.pV.delete({ where: { id } });
  }

  async imprimerPV(id: number, res: Response) {
    try {
      // Get the absolute path to the logo file
      const logoPath = join(process.cwd(), 'assets', 'logo.png');
      let logoBase64 = '';
      
      try {
        if (existsSync(logoPath)) {
          logoBase64 = readFileSync(logoPath, 'base64');
        } else {
          this.logger.warn('Logo not found at path: ' + logoPath);
        }
      } catch (error) {
        this.logger.error('Error loading logo:', error);
      }

      const pv = await this.prisma.prismaClient.pV.findUnique({
        where: { id },
        include: {
          event: {
            include: {
              project: true,
              eventActivities: {
                include: {
                  activity: {
                    include: {
                      taskControls: {
                        include: {
                          taskControl: {
                            include: { task: true }, // Include task details
                          },
                        },
                      },
                    },
                  },
                },
              },
            },
          },
          pvUsers: {
            include: { user: {include: {organization: true}} }, // Include PV user details
          },
        },
      });
  
      if (!pv) {
        throw new NotFoundException(`PV with ID ${id} not found`);
      }
   // Get the absolute path to the logo file
   let logoHtml = '';
   
   try {
     if (existsSync(logoPath)) {
       const logoBase64 = readFileSync(logoPath, 'base64');
       logoHtml = `
         <div style="text-align: center; margin-bottom: 20px;">
           <img src="data:image/png;base64,${logoBase64}" alt="Company Logo" style="max-height: 80px; max-width: 100%;">
         </div>`;
     } else {
       this.logger.warn('Logo not found at path: ' + logoPath);
       logoHtml = '<div class="company-name">PROJECT PI</div>';
     }
   } catch (error) {
     this.logger.error('Error loading logo:', error);
     logoHtml = '<div class="company-name">PROJECT PI</div>';
   }

         const html = `
         <html>
           <head>
             <style>
               @import url('https://fonts.googleapis.com/css2?family=Inter:wght@300;400;500;600;700&display=swap');
               
               * {
                 box-sizing: border-box;
                 margin: 0;
                 padding: 0;
               }
               
               body {
                 font-family: 'Inter', -apple-system, BlinkMacSystemFont, 'Segoe UI', Arial, sans-serif;
                 margin: 0;
                 padding: 20px;
                 background: #ffffff;
                 color: #1a1a1a;
                 line-height: 1.5;
                 font-size: 14px;
                 -webkit-font-smoothing: antialiased;
               }
               
               .document {
                 max-width: 210mm;
                 margin: 0 auto;
                 background: #ffffff;
                 position: relative;
               }
               
               .document-header {
                 text-align: center;
                 padding: 30px 0 40px;
                 border-bottom: 2px solid #E6820A;
                 margin-bottom: 30px;
               }
               
               .logo-section {
                 margin-bottom: 20px;
               }
               
               .company-name {
                 font-size: 32px;
                 font-weight: 700;
                 color: #E6820A;
                 letter-spacing: -0.5px;
                 margin-bottom: 5px;
               }
               
               .document-type {
                 font-size: 20px;
                 font-weight: 600;
                 color: #374151;
                 text-transform: uppercase;
                 letter-spacing: 2px;
                 margin-bottom: 15px;
               }
               
               .document-title {
                 font-size: 18px;
                 font-weight: 500;
                 color: #6b7280;
                 padding: 8px 20px;
                 background: #f8fafc;
                 border-radius: 4px;
                 display: inline-block;
               }
               
               .info-section {
                 display: grid;
                 grid-template-columns: 1fr 1fr;
                 gap: 30px;
                 margin-bottom: 30px;
                 padding: 20px;
                 background: #f9fafb;
                 border-radius: 6px;
               }
               
               .info-item {
                 display: flex;
                 flex-direction: column;
               }
               
               .info-label {
                 font-weight: 600;
                 color: #374151;
                 font-size: 12px;
                 text-transform: uppercase;
                 letter-spacing: 0.5px;
                 margin-bottom: 5px;
               }
               
               .info-value {
                 font-size: 14px;
                 font-weight: 500;
                 color: #1f2937;
               }
               
               .section {
                 margin-bottom: 30px;
                 border: 1px solid #e5e7eb;
                 border-radius: 6px;
                 overflow: hidden;
               }
               
               .section-header {
                 background: #f3f4f6;
                 padding: 15px 20px;
                 border-bottom: 1px solid #e5e7eb;
               }
               
               .section-title {
                 font-size: 16px;
                 font-weight: 600;
                 color: #1f2937;
                 margin: 0;
               }
               
               .section-content {
                 padding: 20px;
               }
               
               table {
                 width: 100%;
                 border-collapse: collapse;
                 font-size: 13px;
                 background: #ffffff;
               }
               
               thead {
                 background: #f9fafb;
               }
               
               th {
                 padding: 12px;
                 text-align: left;
                 font-weight: 600;
                 font-size: 12px;
                 color: #374151;
                 text-transform: uppercase;
                 letter-spacing: 0.3px;
                 border-bottom: 2px solid #e5e7eb;
               }
               
               td {
                 padding: 10px 12px;
                 border-bottom: 1px solid #f3f4f6;
                 vertical-align: middle;
                 color: #1f2937;
               }
               
               tbody tr:nth-child(even) {
                 background: #fafbfc;
               }
               
               tbody tr:last-child td {
                 border-bottom: none;
               }
               
               .task-section {
                 margin: 25px 0;
                 border: 1px solid #d1d5db;
                 border-radius: 6px;
                 overflow: hidden;
               }
               
               .task-header {
                 background: #e5e7eb;
                 padding: 15px 20px;
                 border-bottom: 1px solid #d1d5db;
               }
               
               .task-title {
                 font-size: 16px;
                 font-weight: 600;
                 color: #1f2937;
                 margin: 0;
               }
               
               .status {
                 display: inline-flex;
                 align-items: center;
                 padding: 4px 12px;
                 border-radius: 4px;
                 font-weight: 500;
                 font-size: 12px;
                 text-transform: uppercase;
                 letter-spacing: 0.3px;
               }
               
               .status-conforme {
                 background: #dcfce7;
                 color: #166534;
                 border: 1px solid #bbf7d0;
               }
               
               .status-non-traite {
                 background: #fef3c7;
                 color: #92400e;
                 border: 1px solid #fde68a;
               }
               
               .status-non-conforme {
                 background: #fee2e2;
                 color: #991b1b;
                 border: 1px solid #fecaca;
               }
               
               .evidence-link {
                 display: inline-flex;
                 align-items: center;
                 background: #E6820A;
                 color: white;
                 padding: 6px 12px;
                 border-radius: 4px;
                 font-size: 12px;
                 font-weight: 500;
                 text-decoration: none;
                 transition: background-color 0.2s;
               }
               
               .evidence-link:hover {
                 background: #1d4ed8;
                 color: white;
                 text-decoration: none;
               }
               
               .no-evidence {
                 color: #9ca3af;
                 font-style: italic;
                 font-size: 12px;
               }
               
               .footer {
                 margin-top: 50px;
                 padding: 20px 0;
                 border-top: 1px solid #e5e7eb;
                 text-align: center;
                 color: #6b7280;
                 font-size: 12px;
               }
               
               .footer-content {
                 margin-bottom: 10px;
               }
               
               .confidential {
                 font-size: 11px;
                 color: #9ca3af;
                 font-style: italic;
               }
               
               /* Print styles */
               @media print {
                 body {
                   padding: 0;
                 }
                 
                 .document {
                   box-shadow: none;
                 }
                 
                 .section {
                   break-inside: avoid;
                 }
                 
                 .task-section {
                   break-inside: avoid;
                 }
               }
             </style>
           </head>
           <body>
             <div class="document">
               <div class="document-header">
                <div style="display: flex; justify-content: space-between; align-items: center; margin-bottom: 20px; border-bottom: 1px solid #e5e7eb; padding-bottom: 15px;">
                  ${logoHtml}
                  <div style="text-align: center; flex-grow: 1;">
                    <h1 style="margin: 0; color: #E6820A; font-size: 24px;">Rapport de contrôle</h1>
                  </div>
                  <div style="text-align: right; min-width: 200px;">
                    <div style="font-weight: 600; color: #374151;">REF:</div>
                    <div>${pv.event?.project?.name.toUpperCase().substring(0, 3)}-${pv.event?.project?.id}-${pv.event?.name.toUpperCase().substring(0, 3)}-${pv.event?.id || 'N/A'}</div>
                  </div>
                </div>
                <div class="document-title">${pv.nom}</div>
              </div>
               
               <div class="info-section">
                 <div class="info-item">
                   <div class="info-label">Nom du PV</div>
                   <div class="info-value">${pv.nom}</div>
                 </div>
                 <div class="info-item">
                   <div class="info-label">Localisation</div>
                   <div class="info-value">${pv.zone || 'Non spécifiée'}</div>
                 </div>
                 <div class="info-item">
                   <div class="info-label">Date de création l'événement</div>
                   <div class="info-value">${new Date(pv.createdAt).toLocaleDateString('fr-FR', { 
                     year: 'numeric', 
                     month: 'long', 
                     day: 'numeric' 
                   })}</div>
                 </div>
                 <div class="info-item">
                   <div class="info-label">Événement associé</div>
                   <div class="info-value">${pv.event?.name || 'N/A'}</div>
                 </div>
                 <div class="info-item">
                   <div class="info-label">Projet associé</div>
                   <div class="info-value">${pv.event?.project?.name || 'N/A'}</div>
                 </div>
               </div>
     
               <div class="section">
                 <div class="section-header">
                   <h2 class="section-title">Liste des participants présents</h2>
                 </div>
                 <div class="section-content">
                   <table>
                     <thead>
                       <tr>
                         <th style="width: 60px;">#</th>
                         <th>Nom complet</th>
                         <th>Fonction</th>
   
                         <th style="width: 120px;">Statut</th>
                         <th>Organisation</th>
   
                       </tr>
                     </thead>
                     <tbody>
                       ${pv.pvUsers
                         .map(
                           (user, index) => `
                             <tr>
                               <td><strong>${index + 1}</strong></td>
                               <td>${user.user.firstname} ${user.user.lastname}</td>
                               <td>${user.user.function || 'Non renseigné'}</td>
                               <td><span class="status status-conforme">Participant</span></td>
                               <td>${user.user?.organization?.name || 'Non renseigné'}</td>
   
                               </tr>`
                         )
                         .join('')}
                     </tbody>
                   </table>
                 </div>
               </div>
     
               <div class="section">
                 <div class="section-header">
                   <h2 class="section-title">Activités et contrôles</h2>
                 </div>
                 <div class="section-content">
                   ${Object.entries(
                     pv.event.eventActivities.reduce((acc, activity) => {
                       activity.activity.taskControls.forEach((control) => {
                         const taskName = control.taskControl.task.name || 'N/A';
                         if (!acc[taskName]) {
                           acc[taskName] = [];
                         }
                         acc[taskName].push(control);
                       });
                       return acc;
                     }, {})
                   )
                     .map(
                       ([taskName, controls]) => `
                         <div class="task-section">
                           <div class="task-header">
                             <h3 class="task-title">${taskName}</h3>
                           </div>
                           <div style="padding: 0;">
                             <table>
                               <thead>
                                 <tr>
                                   <th>Tâche de contrôle</th>
                                   <th style="width: 120px;">Statut</th>
                                   <th style="width: 120px;">Preuve</th>
                                   <th style="width: 80px;">Action</th>
                                 </tr>
                               </thead>
                               <tbody>
                                 ${Array.isArray(controls) 
                                   ? controls
                                     .map(
                                       (control) => `
                                         <tr>
                                           <td><strong>${control.taskControl.name}</strong></td>
                                           <td>
                                             <span class="status ${control.status === 'conforme' ? 'status-conforme' : control.status === 'notTraited' ? 'status-non-traite' : 'status-non-conforme'}">
                                               ${control.status === 'conforme' ? 'Conforme' : control.status === 'notTraited' ? 'Non traité' : 'Non conforme'}
                                             </span>
                                           </td>
                                           <td>
                                             ${control.evidencePath
                                               ? `<a href="${control.evidencePath}" class="evidence-link">Consulter</a>`
                                               : '<span class="no-evidence">Aucune preuve</span>'
                                             }
                                           </td>
                                           <td style="text-align: center;">
                                             ${control.status === 'conforme' ? 
                                               '<span style="color: #16a34a; font-size: 16px;">✓</span>' : 
                                               '<span style="color: #dc2626; font-size: 16px;">✗</span>'
                                             }
                                           </td>
                                         </tr>
                                       `
                                     )
                                     .join('')
                                   : '<tr><td colspan="4" style="text-align: center; color: #9ca3af; font-style: italic;">Aucun contrôle disponible</td></tr>'}
                               </tbody>
                             </table>
                           </div>
                         </div>
                       `
                     )
                     .join('')}
                 </div>
               </div>
               
               <div class="footer">
                 <div class="footer-content">
                   <strong>Document généré automatiquement le ${new Date().toLocaleDateString('fr-FR', { 
                     year: 'numeric', 
                     month: 'long', 
                     day: 'numeric',
                     hour: '2-digit',
                     minute: '2-digit'
                   })} par PROJECT PI</strong>
                 </div>
                 <div class="confidential">
                   Ce document est confidentiel et destiné uniquement aux personnes autorisées.
                 </div>
               </div>
             </div>
           </body>
         </html>
       `;
     
   // Generate PDF from HTML using html-pdf-node
   const options = { format: 'A4' };
   const file = { content: html };
   const pdfBuffer = await pdf.generatePdf(file, options);  // Correct method name is generatePdf()

   // Send the PDF as a response
   res.setHeader('Content-Type', 'application/pdf');
   res.setHeader('Content-Disposition', `attachment; filename=PV_${id}.pdf`);
   res.send(pdfBuffer);
    } catch (error) {
      console.error(error);
      this.logger.error('Erreur lors de la génération du PV',);
      this.logger.error(error);

      res.status(500).send('Erreur lors de la génération du PV ' + error);
    }
  }
  
  async createAndSendPdf(id: number): Promise<void> {
    try {
      this.logger.info(`Starting to create and send PDF for PV with ID: ${id}`);
      
      // Fetch PV details with related data
      const pv = await this.prisma.prismaClient.pV.findUnique({
        where: { id },
        include: {
          event: {
            include: {
              project: true,
              eventActivities: {
                include: {
                  activity: {
                    include: {
                      taskControls: {
                        include: {
                          taskControl: {
                            include: { task: true }, // Include task details
                          },
                        },
                      },
                    },
                  },
                },
              },
            },
          },
          pvUsers: {
            include: { user: {include: {organization: true}} }, // Include PV user details
          },
        },
      });
  
      if (!pv) {
        this.logger.error(`PV with ID ${id} not found`);
        throw new NotFoundException(`PV with ID ${id} not found`);
      }
      
      this.logger.info(`Successfully fetched PV data for ID: ${id}`);
      
      // Get the absolute path to the logo file
      const logoPath = join(process.cwd(), 'assets', 'logo.png');
      let logoHtml = '';
      
      try {
        if (existsSync(logoPath)) {
          const logoBase64 = readFileSync(logoPath, 'base64');
          logoHtml = `
            <div style="text-align: center; margin-bottom: 20px;">
              <img src="data:image/png;base64,${logoBase64}" alt="Company Logo" style="max-height: 80px; max-width: 100%;">
            </div>`;
        } else {
          this.logger.warn('Logo not found at path: ' + logoPath);
          logoHtml = '<div class="company-name">PROJECT PI</div>';
        }
      } catch (error) {
        this.logger.error('Error loading logo:', error);
        logoHtml = '<div class="company-name">PROJECT PI</div>';
      }
  
      // Generate HTML content with professional design
      const html = `
      <html>
        <head>
          <style>
            @import url('https://fonts.googleapis.com/css2?family=Inter:wght@300;400;500;600;700&display=swap');
            
            * {
              box-sizing: border-box;
              margin: 0;
              padding: 0;
            }
            
            body {
              font-family: 'Inter', -apple-system, BlinkMacSystemFont, 'Segoe UI', Arial, sans-serif;
              margin: 0;
              padding: 20px;
              background: #ffffff;
              color: #1a1a1a;
              line-height: 1.5;
              font-size: 14px;
              -webkit-font-smoothing: antialiased;
            }
            
            .document {
              max-width: 210mm;
              margin: 0 auto;
              background: #ffffff;
              position: relative;
            }
            
            .document-header {
              text-align: center;
              padding: 30px 0 40px;
              border-bottom: 2px solid #E6820A;
              margin-bottom: 30px;
            }
            
            .logo-section {
              margin-bottom: 20px;
            }
            
            .company-name {
              font-size: 32px;
              font-weight: 700;
              color: #E6820A;
              letter-spacing: -0.5px;
              margin-bottom: 5px;
            }
            
            .document-type {
              font-size: 20px;
              font-weight: 600;
              color: #374151;
              text-transform: uppercase;
              letter-spacing: 2px;
              margin-bottom: 15px;
            }
            
            .document-title {
              font-size: 18px;
              font-weight: 500;
              color: #6b7280;
              padding: 8px 20px;
              background: #f8fafc;
              border-radius: 4px;
              display: inline-block;
            }
            
            .info-section {
              display: grid;
              grid-template-columns: 1fr 1fr;
              gap: 30px;
              margin-bottom: 30px;
              padding: 20px;
              background: #f9fafb;
              border-radius: 6px;
            }
            
            .info-item {
              display: flex;
              flex-direction: column;
            }
            
            .info-label {
              font-weight: 600;
              color: #374151;
              font-size: 12px;
              text-transform: uppercase;
              letter-spacing: 0.5px;
              margin-bottom: 5px;
            }
            
            .info-value {
              font-size: 14px;
              font-weight: 500;
              color: #1f2937;
            }
            
            .section {
              margin-bottom: 30px;
              border: 1px solid #e5e7eb;
              border-radius: 6px;
              overflow: hidden;
            }
            
            .section-header {
              background: #f3f4f6;
              padding: 15px 20px;
              border-bottom: 1px solid #e5e7eb;
            }
            
            .section-title {
              font-size: 16px;
              font-weight: 600;
              color: #1f2937;
              margin: 0;
            }
            
            .section-content {
              padding: 20px;
            }
            
            table {
              width: 100%;
              border-collapse: collapse;
              font-size: 13px;
              background: #ffffff;
            }
            
            thead {
              background: #f9fafb;
            }
            
            th {
              padding: 12px;
              text-align: left;
              font-weight: 600;
              font-size: 12px;
              color: #374151;
              text-transform: uppercase;
              letter-spacing: 0.3px;
              border-bottom: 2px solid #e5e7eb;
            }
            
            td {
              padding: 10px 12px;
              border-bottom: 1px solid #f3f4f6;
              vertical-align: middle;
              color: #1f2937;
            }
            
            tbody tr:nth-child(even) {
              background: #fafbfc;
            }
            
            tbody tr:last-child td {
              border-bottom: none;
            }
            
            .task-section {
              margin: 25px 0;
              border: 1px solid #d1d5db;
              border-radius: 6px;
              overflow: hidden;
            }
            
            .task-header {
              background: #e5e7eb;
              padding: 15px 20px;
              border-bottom: 1px solid #d1d5db;
            }
            
            .task-title {
              font-size: 16px;
              font-weight: 600;
              color: #1f2937;
              margin: 0;
            }
            
            .status {
              display: inline-flex;
              align-items: center;
              padding: 4px 12px;
              border-radius: 4px;
              font-weight: 500;
              font-size: 12px;
              text-transform: uppercase;
              letter-spacing: 0.3px;
            }
            
            .status-conforme {
              background: #dcfce7;
              color: #166534;
              border: 1px solid #bbf7d0;
            }
            
            .status-non-traite {
              background: #fef3c7;
              color: #92400e;
              border: 1px solid #fde68a;
            }
            
            .status-non-conforme {
              background: #fee2e2;
              color: #991b1b;
              border: 1px solid #fecaca;
            }
            
            .evidence-link {
              display: inline-flex;
              align-items: center;
              background: #E6820A;
              color: white;
              padding: 6px 12px;
              border-radius: 4px;
              font-size: 12px;
              font-weight: 500;
              text-decoration: none;
              transition: background-color 0.2s;
            }
            
            .evidence-link:hover {
              background: #1d4ed8;
              color: white;
              text-decoration: none;
            }
            
            .no-evidence {
              color: #9ca3af;
              font-style: italic;
              font-size: 12px;
            }
            
            .footer {
              margin-top: 50px;
              padding: 20px 0;
              border-top: 1px solid #e5e7eb;
              text-align: center;
              color: #6b7280;
              font-size: 12px;
            }
            
            .footer-content {
              margin-bottom: 10px;
            }
            
            .confidential {
              font-size: 11px;
              color: #9ca3af;
              font-style: italic;
            }
            
            /* Print styles */
            @media print {
              body {
                padding: 0;
              }
              
              .document {
                box-shadow: none;
              }
              
              .section {
                break-inside: avoid;
              }
              
              .task-section {
                break-inside: avoid;
              }
            }
          </style>
        </head>
        <body>
          <div class="document">
            <div class="document-header">
             <div style="display: flex; justify-content: space-between; align-items: center; margin-bottom: 20px; border-bottom: 1px solid #e5e7eb; padding-bottom: 15px;">
               ${logoHtml}
               <div style="text-align: center; flex-grow: 1;">
                 <h1 style="margin: 0; color: #E6820A; font-size: 24px;">Rapport de contrôle</h1>
               </div>
               <div style="text-align: right; min-width: 200px;">
                 <div style="font-weight: 600; color: #374151;">REF:</div>
                 <div>${pv.event?.project?.name.toUpperCase().substring(0, 3)}-${pv.event?.project?.id}-${pv.event?.name.toUpperCase().substring(0, 3)}-${pv.event?.id || 'N/A'}</div>
               </div>
             </div>
             <div class="document-title">${pv.nom}</div>
           </div>
            
            <div class="info-section">
              <div class="info-item">
                <div class="info-label">Nom du PV</div>
                <div class="info-value">${pv.nom}</div>
              </div>
              <div class="info-item">
                <div class="info-label">Localisation</div>
                <div class="info-value">${pv.zone || 'Non spécifiée'}</div>
              </div>
              <div class="info-item">
                <div class="info-label">Date de création l'événement</div>
                <div class="info-value">${new Date(pv.createdAt).toLocaleDateString('fr-FR', { 
                  year: 'numeric', 
                  month: 'long', 
                  day: 'numeric' 
                })}</div>
              </div>
              <div class="info-item">
                <div class="info-label">Événement associé</div>
                <div class="info-value">${pv.event?.name || 'N/A'}</div>
              </div>
              <div class="info-item">
                <div class="info-label">Projet associé</div>
                <div class="info-value">${pv.event?.project?.name || 'N/A'}</div>
              </div>
            </div>
  
            <div class="section">
              <div class="section-header">
                <h2 class="section-title">Liste des participants présents</h2>
              </div>
              <div class="section-content">
                <table>
                  <thead>
                    <tr>
                      <th style="width: 60px;">#</th>
                      <th>Nom complet</th>
                      <th>Fonction</th>

                      <th style="width: 120px;">Statut</th>
                      <th>Organisation</th>

                    </tr>
                  </thead>
                  <tbody>
                    ${pv.pvUsers
                      .map(
                        (user, index) => `
                          <tr>
                            <td><strong>${index + 1}</strong></td>
                            <td>${user.user.firstname} ${user.user.lastname}</td>
                            <td>${user.user.function || 'Non renseigné'}</td>
                            <td><span class="status status-conforme">Participant</span></td>
                            <td>${user.user?.organization?.name || 'Non renseigné'}</td>
                          </tr>`
                      )
                      .join('')}
                  </tbody>
                </table>
              </div>
            </div>
  
            <div class="section">
              <div class="section-header">
                <h2 class="section-title">Activités et contrôles</h2>
              </div>
              <div class="section-content">
                ${Object.entries(
                  pv.event.eventActivities.reduce((acc, activity) => {
                    activity.activity.taskControls.forEach((control) => {
                      const taskName = control.taskControl.task.name || 'N/A';
                      if (!acc[taskName]) {
                        acc[taskName] = [];
                      }
                      acc[taskName].push(control);
                    });
                    return acc;
                  }, {})
                )
                  .map(
                    ([taskName, controls]) => `
                      <div class="task-section">
                        <div class="task-header">
                          <h3 class="task-title">${taskName}</h3>
                        </div>
                        <div style="padding: 0;">
                          <table>
                            <thead>
                              <tr>
                                <th>Tâche de contrôle</th>
                                <th style="width: 120px;">Statut</th>
                                <th style="width: 120px;">Preuve</th>
                                <th style="width: 80px;">Action</th>
                              </tr>
                            </thead>
                            <tbody>
                              ${Array.isArray(controls) 
                                ? controls
                                  .map(
                                    (control) => `
                                      <tr>
                                        <td><strong>${control.taskControl.name}</strong></td>
                                        <td>
                                          <span class="status ${control.status === 'conforme' ? 'status-conforme' : control.status === 'notTraited' ? 'status-non-traite' : 'status-non-conforme'}">
                                            ${control.status === 'conforme' ? 'Conforme' : control.status === 'notTraited' ? 'Non traité' : 'Non conforme'}
                                          </span>
                                        </td>
                                        <td>
                                          ${control.evidencePath
                                            ? `<a href="${control.evidencePath}" class="evidence-link">Consulter</a>`
                                            : '<span class="no-evidence">Aucune preuve</span>'
                                          }
                                        </td>
                                        <td style="text-align: center;">
                                          ${control.status === 'conforme' ? 
                                            '<span style="color: #16a34a; font-size: 16px;">✓</span>' : 
                                            '<span style="color: #dc2626; font-size: 16px;">✗</span>'
                                          }
                                        </td>
                                      </tr>
                                    `
                                  )
                                  .join('')
                                : '<tr><td colspan="4" style="text-align: center; color: #9ca3af; font-style: italic;">Aucun contrôle disponible</td></tr>'}
                            </tbody>
                          </table>
                        </div>
                      </div>
                    `
                  )
                  .join('')}
              </div>
            </div>
            
            <div class="footer">
              <div class="footer-content">
                <strong>Document généré automatiquement le ${new Date().toLocaleDateString('fr-FR', { 
                  year: 'numeric', 
                  month: 'long', 
                  day: 'numeric',
                  hour: '2-digit',
                  minute: '2-digit'
                })} par PROJECT PI</strong>
              </div>
              <div class="confidential">
                Ce document est confidentiel et destiné uniquement aux personnes autorisées.
              </div>
            </div>
          </div>
        </body>
      </html>
    `;
  
      // Generate PDF from HTML using html-pdf-node
      const options = { format: 'A4' };
      const file = { content: html };
      const pdfBuffer = await pdf.generatePdf(file, options); // Creates an array buffer
  
      // Define the recipient emails
      const emailList = pv.pvUsers
        .map(user => user.user.email)
        .filter(email => email); // Ensures no undefined or null values
      
      if (emailList.length === 0) {
        this.logger.warn(`No valid email recipients found for PV with ID: ${id}`);
        return;
      }
      
      this.logger.info(`Sending PV email to ${emailList.length} recipients`);
      
      // Create a more descriptive email subject with PV name
      const emailSubject = `Procès-Verbal: ${pv.nom}`;
      
      // Create a more informative email body
      const emailBody = `
        <div style="font-family: 'Inter', Arial, sans-serif; padding: 30px; color: #212121; max-width: 600px; margin: 0 auto; border: 1px solid #e0e0e0; border-radius: 8px; box-shadow: 0 2px 10px rgba(0,0,0,0.05);">
          <div style="text-align: center; margin-bottom: 30px; padding-bottom: 20px; border-bottom: 2px solid #1976d2;">
            <h1 style="color: #1976d2; font-size: 28px; margin: 0;">PROJECT PI</h1>
            <p style="color: #757575; font-size: 16px; margin: 5px 0 0;">Procès-Verbal</p>
          </div>
          
          <p style="font-size: 16px; line-height: 1.6; margin-bottom: 20px;">Bonjour,</p>
          
          <div style="background-color: #f5f5f5; padding: 20px; border-radius: 8px; margin-bottom: 25px;">
            <p style="margin: 0 0 10px; font-size: 16px;">Veuillez trouver ci-joint le Procès-Verbal <strong style="color: #1976d2;">${pv.nom}</strong> daté du ${new Date(pv.createdAt).toLocaleDateString()}.</p>
            
            <table style="width: 100%; border-collapse: collapse; margin-top: 15px;">
              <tr>
                <td style="padding: 8px 0; color: #757575; font-weight: 500; width: 100px;">Zone:</td>
                <td style="padding: 8px 0;">${pv.zone || 'Non spécifiée'}</td>
              </tr>
              <tr>
                <td style="padding: 8px 0; color: #757575; font-weight: 500;">Événement:</td>
                <td style="padding: 8px 0;">${pv.event?.name || 'N/A'}</td>
              </tr>
            </table>
          </div>
          
          <p style="font-size: 14px; color: #757575; margin-bottom: 20px;">Ce document a été généré automatiquement. Merci de ne pas répondre à cet email.</p>
          
          <div style="margin-top: 30px; padding-top: 20px; border-top: 1px solid #e0e0e0;">
            <p style="margin: 0; font-size: 16px;">Cordialement,</p>
            <p style="margin: 5px 0 0; font-weight: 500; color: #1976d2;">L'équipe PROJECT PI</p>
          </div>
        </div>
      `;
      
      // Generate a meaningful filename with PV name and date
      const date = new Date().toISOString().split('T')[0]; // Format: YYYY-MM-DD
      const safeFileName = pv.nom.replace(/[^a-z0-9]/gi, '_').toLowerCase();
      const pdfFilename = `PV_${safeFileName}_${date}.pdf`;
      
      try {
        // Send the email with the PDF attachment using MailService
        await this.mailService.sendEmail(
          emailList,
          emailSubject,
          emailBody,
          [{
            filename: pdfFilename,
            content: pdfBuffer // Directly attach the PDF buffer
          }]
        );
        
        this.logger.info(`Successfully sent PV email with PDF attachment to ${emailList.length} recipients`);
      } catch (emailError) {
        this.logger.error(`Failed to send email: ${emailError.message}`);
        throw new Error(`Failed to send PV email: ${emailError.message}`);
      }
    } catch (error) {
      console.error('Erreur lors de l\'envoi des e-mails', error);
      this.logger.error(`Erreur lors de l'envoi des e-mails pour PV ID ${id}: ${error.message}`);
      throw new Error(`Failed to create and send PV PDF: ${error.message}`);
    }
  }
  
}
