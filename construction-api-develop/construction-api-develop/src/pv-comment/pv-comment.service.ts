import { Injectable, NotFoundException } from '@nestjs/common';
import { CreatePvCommentDto } from './dto/create-pv-comment.dto';
import { UpdatePvCommentDto } from './dto/update-pv-comment.dto';
import { PrismaService } from '../prisma/prisma.service';
import { AddCommentDto } from './dto/add-comment.dto';
import { UpdateCommentDto } from './dto/update-comment.dto';
import { User } from '@prisma/client';
import * as PDFDocument from 'pdfkit';
import * as fs from 'fs';
import * as path from 'path';
import { join } from 'path';
import { existsSync, readFileSync } from 'fs';

// Define PrintPvCommentDto interface until the actual file is created
interface PrintPvCommentDto {
  pvCommentId: number;
  filePath?: string;
  fileName?: string;
}

@Injectable()
export class PvCommentService {
  constructor(private readonly prisma: PrismaService) {}

  async create(createPvCommentDto: CreatePvCommentDto) {
    const { userId, eventId, projectId, zone, nom, comments, userStatut } = createPvCommentDto;

    // Create the pVComment
    const pvComment = await this.prisma.prismaClient.pVComment.create({
      data: { 
        pvCommentUsers: {
          create: userStatut?.map(({ id, status }) => ({
            user: { connect: { id } },  // Connect the user by their userId
            statut: status || 'absent',  // Default to 'absent' if no status provided
          })) || [],
        },
        userId, 
        eventId, 
        zone, 
        nom,
        ...(projectId ? { projectId } : {})
      } 
    });

    // If initial comments are provided, create them
    if (comments && comments.length > 0) {
      for (const comment of comments) {
        await this.prisma.prismaClient.comment.create({
          data: {
            content: comment.content,
            user: { connect: { id: comment.userId } },
            pvComment: { connect: { id: pvComment.id } },
            file: comment.fileId ? { connect: { id: comment.fileId } } : undefined
          }
        });
      }
    }


    // Return the created pVComment with its comments
    return this.findOne(pvComment.id);
  }

  async findAll() {
    // Use raw query to include project relation until Prisma client is regenerated
    const pvComments = await this.prisma.prismaClient.pVComment.findMany({
      include: {
        comments: true,
        pvCommentUsers: true
      }
    });
    
    // Fetch projects separately and merge them
    const projectIds = pvComments
      .filter(pv => pv.projectId)
      .map(pv => pv.projectId);
      
    if (projectIds.length > 0) {
      const projects = await this.prisma.prismaClient.project.findMany({
        where: {
          id: { in: projectIds }
        }
      });
      
      // Attach projects to PV comments
      return pvComments.map(pv => ({
        ...pv,
        project: projects.find(p => p.id === pv.projectId)
      }));
    }
    
    return pvComments;
  }

  async findByEventId(eventId: number) {
    // Use raw query to include project relation until Prisma client is regenerated
    const pvComments = await this.prisma.prismaClient.pVComment.findMany({
      where: { eventId },
      include: {
        project: true,
        comments: {
          include: {
            user: {
              select: {
                firstname: true,
                lastname: true,
                image: true
              }
            },
            file: true
          }
        }
      }
    });
    
    return pvComments;
  }

  async findByUserId(userId: number) {
    // Use raw query to include project relation until Prisma client is regenerated
    const pvComments = await this.prisma.prismaClient.pVComment.findMany({
      where: { userId },
      include: {
        comments: true
      }
    });
    
    // Fetch projects separately and merge them
    const projectIds = pvComments
      .filter(pv => pv.projectId)
      .map(pv => pv.projectId);
      
    if (projectIds.length > 0) {
      const projects = await this.prisma.prismaClient.project.findMany({
        where: {
          id: { in: projectIds }
        }
      });
      
      // Attach projects to PV comments
      return pvComments.map(pv => ({
        ...pv,
        project: projects.find(p => p.id === pv.projectId)
      }));
    }
    
    return pvComments;
  }
  
  async findByProjectId(projectId: number) {
    // Use raw query to include project relation until Prisma client is regenerated
    const pvComments = await this.prisma.prismaClient.pVComment.findMany({
      where: { 
        // Use type assertion for projectId
        projectId: projectId as unknown as number
      },
      include: {
        comments: {
          include: {
            user: true,
            file: true
          }
        }
      
      }
    });
    
    // Fetch project separately and merge it
    if (pvComments.length > 0) {
      const project = await this.prisma.prismaClient.project.findUnique({
        where: { id: projectId }
      });
      
      // Attach project to PV comments
      return pvComments.map(pv => ({
        ...pv,
        project
      }));
    }
    
    return pvComments;
  }

  async findOne(id: number) {
    // Use raw query to include project relation until Prisma client is regenerated
    const pvComment = await this.prisma.prismaClient.pVComment.findUnique({
      where: { id },
      include: {
        comments: true
      }
    });
    
    // Fetch project separately if projectId exists
    if (pvComment && 'projectId' in pvComment && pvComment.projectId) {
      const project = await this.prisma.prismaClient.project.findUnique({
        where: { id: (pvComment as any).projectId }
      });
      
      return {
        ...pvComment,
        project
      };
    }
    
    return pvComment;
  }

  async update(id: number, updatePvCommentDto: UpdatePvCommentDto) {
    // Check if the pVComment exists
    await this.findOne(id);
    
    // Extract comments from the DTO to handle them separately
    const { comments, ...pvCommentData } = updatePvCommentDto;
    
    // Update the PV comment data
    const updatedPvComment = await this.prisma.prismaClient.pVComment.update({
      where: { id },
      data: pvCommentData,
      include: {
        comments: true
      }
    });
    
    // Handle comments if they are provided
    if (comments && comments.length > 0) {
      for (const comment of comments) {
        await this.prisma.prismaClient.comment.create({
          data: {
            content: comment.content,
            user: { connect: { id: comment.userId } },
            pvComment: { connect: { id } },
            file: { connect: { id: comment.fileId } }
          }
        });
      }
      
      // Fetch the updated PV comment with all comments
      return this.findOne(id);
    }
    
    return updatedPvComment;
  }

  async remove(id: number) {
    // Check if the pVComment exists
    await this.findOne(id);

    // Delete the pVComment (this will cascade delete all associated comments)
    return this.prisma.prismaClient.pVComment.delete({
      where: { id }
    });
  }

  async addComment(addCommentDto: AddCommentDto) {
    const { content, userId, pvCommentId } = addCommentDto;

    // Check if the pVComment exists
    await this.findOne(pvCommentId);

    // Create the new comment
    const comment = await this.prisma.prismaClient.comment.create({
      data: {
        content,
        user: { connect: { id: userId } },
        pvComment: { connect: { id: pvCommentId } },
        file: { connect: { id: addCommentDto.fileId } }
      }
    });

    return comment;
  }

  async getCommentsByPvCommentId(pvCommentId: number) {
    // Check if the pVComment exists
    await this.findOne(pvCommentId);

    return this.prisma.prismaClient.comment.findMany({
      where: { pvCommentId },
      orderBy: {
        dateCreated: 'asc'
      }
    });
  }

  async deleteComment(commentId: number) {
    const comment = await this.prisma.prismaClient.comment.findUnique({
      where: { id: commentId }
    });

    if (!comment) {
      throw new NotFoundException(`Comment with ID ${commentId} not found`);
    }

    return this.prisma.prismaClient.comment.delete({
      where: { id: commentId }
    });
  }

  async updateComment(updateCommentDto: UpdateCommentDto) {
    const { id, content, fileId } = updateCommentDto;

    // Check if the comment exists
    const comment = await this.prisma.prismaClient.comment.findUnique({
      where: { id }
    });

    if (!comment) {
      throw new NotFoundException(`Comment with ID ${id} not found`);
    }

    // Update the comment
    const updateData: any = { content };
    
    // If fileId is provided, update the file relation
    if (fileId) {
      updateData.file = { connect: { id: fileId } };
    }

    return this.prisma.prismaClient.comment.update({
      where: { id },
      data: updateData,
      include: {
        user: {
          select: {
            id: true,
            firstname: true,
            lastname: true,
            image: true
          }
        },
        file: true
      }
    });
  }

  async getCommentById(id: number) {
    const comment = await this.prisma.prismaClient.comment.findUnique({
      where: { id },
      include: {
        user: {
          select: {
            id: true,
            firstname: true,
            lastname: true,
            image: true
          }
        },
        file: true
      }
    });

    if (!comment) {
      throw new NotFoundException(`Comment with ID ${id} not found`);
    }

    return comment;
  }

/**
 * Generate a PDF document for a PV Comment with a clean, professional design
 * @param printDto The data needed to generate the PDF
 * @returns The path to the generated PDF file
 */
async generatePvCommentPdf(printDto: PrintPvCommentDto): Promise<{ filePath: string, fileName: string }> {
  const { pvCommentId } = printDto;
  
  try {
    // Fetch PV Comment data with all related information in a single query
    const pvComment = await this.prisma.prismaClient.pVComment.findUnique({
      where: { id: pvCommentId },
      include: { 
        project: true,
        comments: { 
          include: { 
            user: { include: { organization: true } },
            file: true // Include file data for comments
          }, 
          orderBy: { dateCreated: 'asc' } 
        },
        pvCommentUsers: { 
          include: { 
            user: { include: { organization: true } } 
          } 
        }
      }
    });

    if (!pvComment) {
      throw new NotFoundException(`Commentaire PV avec ID ${pvCommentId} introuvable`);
    }

    // Fetch related user and event data in parallel
    const [user, event] = await Promise.all([
      this.prisma.prismaClient.user.findUnique({ 
        where: { id: pvComment.userId } 
      }),
      this.prisma.prismaClient.event.findUnique({ 
        where: { id: pvComment.eventId } 
      })
    ]);
    
    const uploadsDir = path.join(process.cwd(), 'uploads', 'pdfs');
    
    // Ensure uploads directory exists
    try {
      if (!fs.existsSync(uploadsDir)) {
        fs.mkdirSync(uploadsDir, { recursive: true });
      }
    } catch (error) {
      throw new Error(`Erreur lors de la création du répertoire de téléchargement: ${error.message}`);
    }

    const fileName = `pv-commentaire-${pvCommentId}-${Date.now()}.pdf`;
    const filePath = path.join(uploadsDir, fileName);
    const logoPath = join(process.cwd(), 'assets', 'logo.png');
    
    // Create PDF document with better metadata
    const doc = new PDFDocument({
      size: 'A4',
      margin: 40, // Reduced margin to maximize content space
      bufferPages: true, // Enable buffering for better page management
      info: {
        Title: `Commentaire PV - ${pvComment.nom}`,
        Author: user ? `${user.firstname || ''} ${user.lastname || ''}` : 'Inconnu',
        Subject: 'Rapport de Commentaire PV',
        Keywords: 'construction, pv, commentaire',
        CreationDate: new Date(),
      }
    });
  
    const stream = fs.createWriteStream(filePath);
    doc.pipe(stream);
    
    // Define consistent page margins and content area
    const pageMargin = 40; // Reduced margin
    const contentWidth = doc.page.width - (pageMargin * 2);
    const maxContentHeight = doc.page.height - (pageMargin * 2) - 50; // Leave space for footer

    // Generate auto reference number
    const autoRef = `PV-${pvCommentId}-${new Date().getFullYear()}-${String(new Date().getMonth() + 1).padStart(2, '0')}`;

    // =================== HEADER WITH LOGO ===================
    // Add company logo and header in a more compact layout
    try {
      const logoPath = join(process.cwd(), 'assets', 'logo.png');
      if (existsSync(logoPath)) {
        // Add logo image with proper dimensions
        doc.image(logoPath, pageMargin, pageMargin, { 
          width: 100,  // Smaller width
          height: 35,  // Smaller height
          fit: [100, 35],  // Ensure image fits within these dimensions
          align: 'left',
          valign: 'top'
        });
      } else {
        console.warn('Logo not found at:', logoPath);
      }
    } catch (error) {
      console.error('Error loading logo:', error);
    }
    
    // Header text - positioned to the right of the logo
    doc.fontSize(18) // Smaller font size
       .fillColor('#333333')
       .font('Helvetica-Bold')
       .text('PROCÈS-VERBAL', 120, pageMargin);
    
    // Auto-generated reference - positioned directly below the header text
    doc.fontSize(10) // Smaller font size
       .fillColor('#666666')
       .font('Helvetica')
       .text(`Réf: ${autoRef}`, 120, pageMargin + 20); // Less vertical spacing
    
    // Date - positioned at the right side of the header
    doc.fontSize(9) // Smaller font size
       .fillColor('#666666')
       .text(`Généré le ${new Date().toLocaleDateString('fr-FR')}`, pageMargin, pageMargin, {
         align: 'right',
         width: contentWidth
       });
    
    // Header separator line - positioned closer to the header text
    doc.moveTo(pageMargin, pageMargin + 40) // Less vertical spacing
       .lineTo(doc.page.width - pageMargin, pageMargin + 40)
       .lineWidth(0.75) // Thinner line
       .stroke('#cccccc');

    // =================== MAIN INFORMATION ===================
    let currentY = pageMargin + 50; // Start closer to header
    
    // Section title with background - more compact
    doc.rect(pageMargin, currentY, contentWidth, 25) // Reduced height
       .fillAndStroke('#f0f0f0', '#cccccc');
       
    doc.fontSize(12) // Smaller font
       .fillColor('#333333')
       .font('Helvetica-Bold')
       .text('INFORMATIONS GÉNÉRALES', pageMargin + 10, currentY + 6); // Adjusted vertical position
    
    currentY += 30; // Less spacing
    
    // Information table - more compact layout
    const infoData = [
      ['Nom du PV', pvComment.nom],
      ['Zone', pvComment.zone],
      ['Créé par', user ? `${user.firstname || ''} ${user.lastname || ''}` : 'Inconnu'],
      ['Date de création', new Date(pvComment.dateCreated).toLocaleDateString('fr-FR')],
      ['Événement', event?.name || 'Non assigné'],
      ['Projet', pvComment.project?.name || pvComment.projectId || 'Non assigné']
    ];
    
    // Table header - more compact
    doc.rect(pageMargin, currentY, contentWidth, 20) // Reduced height
       .fill('#f5f5f5')
       .stroke('#cccccc');
    
    doc.fontSize(9) // Smaller font
       .fillColor('#333333')
       .font('Helvetica-Bold')
       .text('INFORMATION', pageMargin + 10, currentY + 6); // Adjusted vertical position
    
    doc.text('DÉTAIL', pageMargin + 200, currentY + 6); // Adjusted vertical position
    
    currentY += 20; // Less spacing
    
    // Table rows - more compact
    infoData.forEach((row, index) => {
      const isEven = index % 2 === 0;
      
      doc.rect(pageMargin, currentY, contentWidth, 20) // Reduced height
         .fill(isEven ? '#ffffff' : '#f9f9f9')
         .stroke('#cccccc');
      
      doc.fontSize(9) // Smaller font
         .fillColor('#333333')
         .font('Helvetica-Bold')
         .text(row[0], pageMargin + 10, currentY + 6); // Adjusted vertical position
      
      doc.fontSize(9) // Smaller font
         .fillColor('#333333')
         .font('Helvetica')
         .text(row[1] || 'Non spécifié', pageMargin + 200, currentY + 6, { width: 280 }); // Adjusted vertical position
      
      currentY += 20; // Less spacing
    });

    // =================== ASSOCIATED USERS ===================
    currentY += 25; // Less spacing from previous section
    
    // Section title with background - more compact
    doc.rect(pageMargin, currentY, contentWidth, 25) // Reduced height
       .fillAndStroke('#f0f0f0', '#cccccc');
       
    doc.fontSize(12) // Smaller font
       .fillColor('#333333')
       .font('Helvetica-Bold')
       .text('UTILISATEURS ASSOCIÉS', pageMargin + 10, currentY + 6); // Adjusted vertical position
    
    currentY += 30; // Less spacing
    
    // Retrieve users with simplified logging
    let pvCommentUsers = [];
    try {
      pvCommentUsers = pvComment.pvCommentUsers.map(row => ({
        id: row.id, 
        userId: row.userId,
        user: {
          id: row.userId,
          firstname: row.user?.firstname,
          lastname: row.user?.lastname,
          email: row.user?.email,
          function: row.user?.function,
          organization: row.user?.organization
        }
      }));
    } catch (error) {
      console.error('Erreur lors de la récupération des utilisateurs PVComment:', error);
    }
    
    if (pvCommentUsers.length > 0) {
      // Table header - more compact
      doc.rect(pageMargin, currentY, contentWidth, 20) // Reduced height
         .fill('#f5f5f5')
         .stroke('#cccccc');
      
      doc.fontSize(9) // Smaller font
         .fillColor('#333333')
         .font('Helvetica-Bold')
         .text('NOM COMPLET', pageMargin + 10, currentY + 6); // Adjusted vertical position
      
      doc.text('ROLE', pageMargin + 150, currentY + 6); // Adjusted vertical position
      
      doc.text('ORGANISATION', pageMargin + 320, currentY + 6); // Adjusted vertical position
      
      currentY += 20; // Less spacing
      
      // User rows - more compact
      pvCommentUsers.forEach((user, index) => {
        // Check for page break BEFORE adding content
        if (currentY > doc.page.height - 100) { // Less space reserved for footer
          doc.addPage();
          currentY = pageMargin + 40; // Start closer to the top on new pages
        }
        
        const isEven = index % 2 === 0;
        
        doc.rect(pageMargin, currentY, contentWidth, 20) // Reduced height
           .fill(isEven ? '#ffffff' : '#f9f9f9')
           .stroke('#cccccc');
        
        // Safely access user properties with fallbacks
        const fullName = [user?.user?.firstname, user?.user?.lastname]
          .filter(Boolean)
          .join(' ') || 'Inconnu';
          
        const userRole = user?.user?.function || 'Inconnu';
        const orgName = user?.user?.organization?.name || 'Inconnu';
        
        doc.fontSize(8) // Smaller font
           .fillColor('#333333')
           .font('Helvetica')
           .text(fullName, pageMargin + 10, currentY + 6, { width: 130 }); // Adjusted vertical position
        
        doc.text(userRole, pageMargin + 150, currentY + 6, { width: 160 }); // Adjusted vertical position
        
        doc.text(orgName, pageMargin + 320, currentY + 6, { width: 170 }); // Adjusted vertical position
        
        currentY += 20; // Less spacing
      });
    } else {
      // More compact "no users" message
      const neededSpace = 40; // Reduced space needed for the message
      const availableSpace = doc.page.height - currentY - 80; // Less space reserved for footer
      
      if (availableSpace < neededSpace) {
        doc.addPage();
        currentY = pageMargin + 40; // Start closer to the top on new pages
      }
      
      doc.rect(pageMargin, currentY, contentWidth, 30) // Reduced height
         .fill('#f9f9f9')
         .stroke('#cccccc');
      
      doc.fontSize(10) // Smaller font
         .fillColor('#666666')
         .font('Helvetica')
         .text('Aucun utilisateur associé', pageMargin, currentY + 10, { // Adjusted vertical position
           align: 'center',
           width: contentWidth
         });
      
      currentY += 40; // Less spacing
    }

    // =================== COMMENTS SECTION ===================
    currentY += 25; // Less spacing from previous section
    
    // Section title with background - more compact
    doc.rect(pageMargin, currentY, contentWidth, 25) // Reduced height
       .fillAndStroke('#f0f0f0', '#cccccc');
       
    doc.fontSize(12) // Smaller font
       .fillColor('#333333')
       .font('Helvetica-Bold')
       .text('COMMENTAIRES', pageMargin + 10, currentY + 6); // Adjusted vertical position
    
    currentY += 30; // Less spacing
    
    // We already have comments from the initial query with file data included
    const comments = pvComment.comments;
    
    if (comments.length === 0) {
      // More compact "no comments" message
      const neededSpace = 40; // Reduced space needed
      const availableSpace = doc.page.height - currentY - 80; // Less space reserved for footer
      
      if (availableSpace < neededSpace) {
        doc.addPage();
        currentY = pageMargin + 40; // Start closer to the top on new pages
      }
      
      doc.rect(pageMargin, currentY, contentWidth, 30) // Reduced height
         .fill('#f9f9f9')
         .stroke('#cccccc');
      
      doc.fontSize(10) // Smaller font
         .fillColor('#666666')
         .font('Helvetica')
         .text('Aucun commentaire disponible', pageMargin, currentY + 10, { // Adjusted vertical position
           align: 'center',
           width: contentWidth
         });
    } else {
      for (const [index, comment] of comments.entries()) {
        // Measure text to determine how much space we need
        const commentTextOptions = {
          width: contentWidth - 20,
          align: 'left'
        };
        
        // Calculate base space needed for this comment
        const estimatedTextHeight = Math.max(40, doc.heightOfString(comment.content, commentTextOptions));
        let neededSpace = estimatedTextHeight + 50; // Text + header + margins
        
        // Add space for image if present
        const hasImage = comment.file && comment.file.path;
        if (hasImage) {
          neededSpace += 150; // Additional space for image
        }
        
        // Check for page break BEFORE adding content
        if (currentY + neededSpace > doc.page.height - 80) { // Less space reserved for footer
          doc.addPage();
          currentY = pageMargin + 40; // Start closer to the top on new pages
        }
        
        // Get comment author from the included data
        const commentUser = comment.user;
        
        // Calculate the actual height needed for this comment's content
        const actualTextHeight = Math.max(40, doc.heightOfString(comment.content, commentTextOptions));
        let containerHeight = actualTextHeight + 40; // Less space for header and author info
        
        // Add height for image if present
        if (hasImage) {
          containerHeight += 150; // Additional height for image
        }
        
        // Comment container with rounded corners - more compact
        doc.roundedRect(pageMargin, currentY, contentWidth, containerHeight, 5)
           .fillAndStroke('#ffffff', '#cccccc');
        
        // Comment header with background - more compact
        doc.roundedRect(pageMargin, currentY, contentWidth, 20, 5) // Reduced height
           .fillAndStroke('#f5f5f5', '#cccccc');
        
        // Comment number - more compact
        doc.fontSize(9) // Smaller font
           .fillColor('#333333')
           .font('Helvetica-Bold')
           .text(`Commentaire #${index + 1}`, pageMargin + 10, currentY + 6); // Adjusted vertical position
        
        // Author and date - more compact
        doc.fontSize(8) // Smaller font
           .fillColor('#666666')
           .font('Helvetica')
           .text(`Par: ${commentUser ? `${commentUser.firstname || ''} ${commentUser.lastname || ''}` : 'Utilisateur inconnu'}`, pageMargin + 10, currentY + 25); // Adjusted vertical position
        
        const commentDate = new Date(comment.dateCreated);
        doc.text(`Date: ${commentDate.toLocaleString('fr-FR')}`, pageMargin + 300, currentY + 25); // Adjusted vertical position
        
        let contentY = currentY + 40; // Starting position for content
        
        // Comment content - more compact
        doc.fontSize(9) // Smaller font
           .fillColor('#333333')
           .font('Helvetica')
           .text(comment.content, pageMargin + 10, contentY, {
             width: contentWidth - 20,
             align: 'left'
           });
        
        // Add image if present
        if (hasImage) {
          try {
            const imagePath = join(process.cwd(), comment.file.path);
            if (existsSync(imagePath)) {
              // Position image below text
              const imageY = contentY + actualTextHeight + 10;
              
              // Add image with proper dimensions
              doc.image(imagePath, pageMargin + 10, imageY, { 
                fit: [contentWidth - 20, 140], // Constrain image size
                align: 'center'
              });
            }
          } catch (error) {
            console.error(`Error adding image to comment #${index + 1}:`, error);
          }
        }
        
        currentY += containerHeight + 5; // Less spacing between comments
        
        // Add a subtle separator between comments
        if (index < comments.length - 1) {
          doc.moveTo(pageMargin + 20, currentY - 2) // Closer to comment
             .lineTo(doc.page.width - pageMargin - 20, currentY - 2)
             .dash(2, { space: 2 }) // Smaller dash
             .stroke('#cccccc');
          doc.undash(); // Reset dash pattern
        }
      }
    }

    // =================== ENHANCED FOOTER ===================
    // Function to add a consistent header to each page - more compact
    const addHeader = (pageNum, totalPages) => {
      // Only add full header to first page, simplified header to other pages
      if (pageNum === 0) {
        // First page already has the header from above code
        return;
      }
      
      // For subsequent pages, add a simplified header
      doc.fontSize(10) // Smaller font
         .fillColor('#333333')
         .font('Helvetica-Bold')
         .text('PROCÈS-VERBAL', pageMargin, pageMargin);
      
      doc.fontSize(8) // Smaller font
         .fillColor('#666666')
         .font('Helvetica')
         .text(`Réf: ${autoRef}`, pageMargin, pageMargin + 15); // Less spacing
      
      // Header separator line - thinner
      doc.moveTo(pageMargin, pageMargin + 30) // Less spacing
         .lineTo(doc.page.width - pageMargin, pageMargin + 30)
         .lineWidth(0.75) // Thinner line
         .stroke('#cccccc');
    };
    
    // Enhanced footer function - more compact
    const addFooter = (pageNum, totalPages) => {
      const footerY = doc.page.height - 40; // Less space for footer
      
      // Footer separator line - thinner
      doc.moveTo(pageMargin, footerY)
         .lineTo(doc.page.width - pageMargin, footerY)
         .lineWidth(0.75) // Thinner line
         .stroke('#cccccc');
      
      // Company info on left
      doc.fontSize(8) // Smaller font
         .fillColor('#666666')
         .font('Helvetica')
         .text('ZETABOX - Système de Gestion de Construction', pageMargin, footerY + 8); // Less spacing
      
      // Page numbers centered
      doc.fontSize(8) // Smaller font
         .fillColor('#666666')
         .text(`Page ${pageNum + 1} sur ${totalPages}`, 0, footerY + 8, { // Less spacing
           align: 'center',
           width: doc.page.width
         });
      
      // Generation date on right
      doc.fontSize(8) // Smaller font
         .fillColor('#666666')
         .text(`Document généré le ${new Date().toLocaleString('fr-FR')}`, pageMargin, footerY + 8, { // Less spacing
           align: 'right',
           width: contentWidth
         });
    };
    
    // Add headers and footers only to pages with content - optimized
    const addHeadersAndFooters = () => {
      try {
        // Get actual page count from buffer
        const pageRange = doc.bufferedPageRange();
        const totalPages = pageRange.count;
        
        // Process all pages
        for (let i = 0; i < totalPages; i++) {
          doc.switchToPage(i);
          addHeader(i, totalPages);
          addFooter(i, totalPages);
        }
      } catch (error) {
        console.warn('Error adding headers/footers:', error.message);
        // Fallback: add footer to current page
        addFooter(0, 1);
      }
    };
    
    addHeadersAndFooters();
    
    // Finalize PDF
    doc.end();

    return new Promise((resolve, reject) => {
      stream.on('finish', () => {
        try {
          resolve({
            filePath,
            fileName,
          });
        } catch (error) {
          reject(new Error(`Erreur lors de la finalisation du PDF: ${error.message}`));
        }
      });
      
      stream.on('error', (error) => {
        reject(new Error(`Erreur lors de la génération du PDF: ${error.message}`));
      });
    });
  } catch (error) {
    // Handle specific error types
    if (error instanceof NotFoundException) {
      throw error; // Re-throw not found errors
    }
    
    // Log the full error for debugging
    console.error('Error in generatePvCommentPdf:', error);
    
    // Provide a user-friendly error message
    throw new Error(`Une erreur est survenue lors de la génération du PDF: ${error.message}`);
  }
}
private getTimeAgo(date: Date): string {
  const now = new Date();
  const diffMs = now.getTime() - new Date(date).getTime();
  const diffMins = Math.floor(diffMs / 60000);
  const diffHours = Math.floor(diffMins / 60);
  const diffDays = Math.floor(diffHours / 24);
  
  if (diffDays > 0) return `il y a ${diffDays} jour${diffDays > 1 ? 's' : ''}`;
  if (diffHours > 0) return `il y a ${diffHours} heure${diffHours > 1 ? 's' : ''}`;
  if (diffMins > 0) return `il y a ${diffMins} minute${diffMins > 1 ? 's' : ''}`;
  return 'à l\'instant';
}
}

