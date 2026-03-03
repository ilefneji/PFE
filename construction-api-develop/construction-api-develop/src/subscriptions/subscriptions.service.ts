import { Injectable, NotFoundException, forwardRef, Inject } from '@nestjs/common';
import { CreateSubscriptionDto } from './dto/create-subscription.dto';
import { UpdateSubscriptionDto } from './dto/update-subscription.dto';
import { PrismaService } from '../prisma/prisma.service';
import { UserSubscriptionService } from '../user-subscription/user-subscription.service';
import { ConfigService } from '../config/config.service';
import { PaymentHistoryService } from '../payment-history/payment-history.service';
import { NotificationService } from '../notification/notification.service';
import * as PDFDocument from 'pdfkit';
import * as fs from 'fs';
import * as path from 'path';
import axios from 'axios';

@Injectable()
export class SubscriptionsService {
  constructor(
    private readonly prisma: PrismaService,
    @Inject(forwardRef(() => UserSubscriptionService))
    private readonly userSubscriptionService: UserSubscriptionService,
    private readonly configService: ConfigService,
    private readonly paymentHistoryService: PaymentHistoryService,
    private readonly notificationService: NotificationService
  ) { }

  async create(createSubscriptionDto: CreateSubscriptionDto) {
    try {
      // Validate that either projectId or organizationId is provided
      if (!createSubscriptionDto.projectId && !createSubscriptionDto.organizationId) {
        throw new Error('Either projectId or organizationId must be provided');
      }

      // Get config for price subscription
      const config = await this.configService.findFirst();
      const pricePerUser = config.priceSubscription;
      
      // Calculate total price based on number of users
      const userCount = createSubscriptionDto.userIds?.length || 0;
      const priceTotal = pricePerUser * userCount;
      
      // Create the subscription with calculated price
      const subscription = await this.prisma.prismaClient.subscription.create({ 
        data: { 
          ...createSubscriptionDto,
          priceTotal
        } 
      });
      
      // If userIds are provided, create SubscriptionUser entries
      if (createSubscriptionDto.userIds && createSubscriptionDto.userIds.length > 0) {
        for (const userId of createSubscriptionDto.userIds) {
          try {
            await this.userSubscriptionService.create({
              userId,
              subscriptionId: subscription.id,
              isPaid: false
            });
          } catch (error) {
            console.error(`Failed to create user subscription for userId ${userId}:`, error.message);
            // Continue with other users even if one fails
          }
        }
      }
      
      return subscription;
    } catch (error) {
      throw new Error(error.message || "Failed to create subscription");
    }
  }

  async findSubscriptionsByProject(projectId: number, organizationId?: number) {
    if (!projectId) {
      throw new Error('Project ID is required');
    }
    
    try {
      const subscriptions = await this.prisma.prismaClient.subscription.findMany({
        where: {
          projectId: projectId,
          organizationId: organizationId
        },
        include: {
          project: { 
            include: { 
              userProjects: { 
                where: organizationId ? {
                  user: {
                    organizationId: organizationId
                  }
                } : undefined,
                include: { 
                  user: true 
                } 
              } 
            } 
          }
        }
      });
      
      return subscriptions;
    } catch (error) {
      console.error(`Error fetching subscriptions for project ${projectId}:`, error.message);
      throw new Error(`Failed to fetch subscriptions for project: ${error.message}`);
    }
  }

  async findSubscriptionsByOrganization(organizationId: number) {
    if (!organizationId) {
      throw new Error('Organization ID is required');
    }
    
    try {
      const subscriptions = await this.prisma.prismaClient.subscription.findMany({
        where: {
          organizationId: organizationId
        },
        include: {
          organization: { include: { users: true } }
        }
      });
      
      return subscriptions;
    } catch (error) {
      console.error(`Error fetching subscriptions for organization ${organizationId}:`, error.message);
      throw new Error(`Failed to fetch subscriptions for organization: ${error.message}`);
    }
  }

  async findSubscriptionsByUserID(userId: number, organizationId?: number) {
    if (!userId) {
      throw new Error('User ID is required');
    }
    
    try {
      // Find all subscriptions where this user is associated via SubscriptionUser
      const subscriptions = await this.prisma.prismaClient.subscription.findMany({
        where: {
          organizationId: organizationId,
          project: {
            userProjects: {
              some: {
                userId: userId
              }
            }
          }
        },
        include: {
          project: { 
            include: { 
              userProjects: { 
                where: organizationId ? {
                  user: {
                    organizationId: organizationId
                  }
                } : undefined,
                include: { 
                  user: true 
                } 
              } 
            } 
          },
          subscriptionUsers: {
            include: {
              user: true
            },
            where: {
              userId: userId
            }
          }
        }
      });
      
      return subscriptions;
    } catch (error) {
      console.error(`Error fetching subscriptions for user ${userId}:`, error.message);
      throw new Error(`Failed to fetch subscriptions for user: ${error.message}`);
    }
  }

  async findAll(projectId: number, userId: number, organizationId?: number) {
    let filters: Record<string, any> = {};
    
    // If projectId is provided, filter by project
    if (projectId) {
      filters.projectId = projectId;
      
      // Add user project filter only when filtering by project
      filters.project = {
        userProjects: {
          some: {
            userId,
            status: "accepted"
          }
        }
      };
    }
    
    // If organizationId is provided, filter by organization
    if (organizationId) {
      filters.organizationId = organizationId;
    }
    
    // If neither projectId nor organizationId is provided, filter by user's projects
    if (!projectId && !organizationId) {
      filters.project = {
        userProjects: {
          some: {
            userId,
            status: "accepted"
          }
        }
      };
    }
    
    const subscriptions = await this.prisma.prismaClient.subscription.findMany({
      where: filters,
      include: {
        project: { include: { userProjects: { include: { user: true } } } },
        organization: { include: { users: true } }
      }
    });
    
    // Enhance subscriptions with user subscription details
    for (const subscription of subscriptions) {
      try {
        // Get all user subscriptions for this subscription
        const userSubscriptions = await this.userSubscriptionService.findAll(subscription.id);
      } catch (error) {
        console.error(`Error fetching user subscriptions for subscription ${subscription.id}:`, error.message);
      }
    }
    
    return subscriptions;
  }

  async findOne(id: number) {
    const subscription = await this.prisma.prismaClient.subscription.findUnique({
      where: { id },
      include: {
        project: true,
        organization: true
      }
    });
    
    if (!subscription) {
      throw new NotFoundException(`Subscription with ID ${id} not found`);
    }
    
    // Get user subscriptions for this subscription
    try {
      const userSubscriptions = await this.userSubscriptionService.findAll(subscription.id);
    } catch (error) {
      console.error(`Error fetching user subscriptions for subscription ${id}:`, error.message);
    }
    
    return subscription;
  }

  async update(id: number, updateSubscriptionDto: UpdateSubscriptionDto) {
    const { userIds, ...rest } = updateSubscriptionDto;
    
    // Get the current subscription to check for status change
    const currentSubscription = await this.prisma.prismaClient.subscription.findUnique({
      where: { id }
    });

    // If userIds are provided, recalculate priceTotal
    if (userIds) {
  
      // Update the subscription with new priceTotal
      const subscription = await this.prisma.prismaClient.subscription.update({
        where: { id },
        data: {
          ...rest,
          userIds,
          priceTotal: currentSubscription.price * userIds.length
        },
      });

      // Check if status is being updated to 'paid'
      if (rest.status === 'paid' && currentSubscription.status !== 'paid') {
        // Create payment history record
        await this.paymentHistoryService.create({
          subscriptionId: id,
          amount: subscription.priceTotal,
          paymentMethod: rest.konnectIdPaiment ? 'konnect' : undefined,
          paymentRef: rest.konnectIdPaiment,
          notes: `Payment recorded on ${new Date().toISOString()}`,
        });
        
        // Send notification to users associated with this subscription
        try {
          
          if (userIds.length > 0) {
            await this.notificationService.addNotifications(
              userIds,
              'subscription',
              id,
              `Le paiement de votre abonnement pour ${subscription.month}/${subscription.year} a été effectué avec succès.`,
              'success',
              true,
              'Paiement Effectué'
            );
          }
        } catch (error) {
          console.error(`Error sending payment notifications for subscription ${id}:`, error.message);
        }
      }

      // Update or create subscription users
      if (userIds && userIds.length > 0) {
        // Delete existing subscription users not in the new list
        await this.prisma.prismaClient.subscriptionUser.deleteMany({
          where: {
            subscriptionId: id,
            userId: { notIn: userIds },
          },
        });

        // Get existing subscription users
        const existingUsers = await this.prisma.prismaClient.subscriptionUser.findMany({
          where: { subscriptionId: id },
          select: { userId: true },
        });
        const existingUserIds = existingUsers.map((user) => user.userId);
        
        // Update existing subscription users to set isPaid to true
        if (existingUserIds.length > 0) {
          await this.prisma.prismaClient.subscriptionUser.updateMany({
            where: { 
              subscriptionId: id,
              userId: { in: existingUserIds }
            },
            data: { isPaid: true }
          });
        }

        // Create new subscription users for users not already associated
        const newUserIds = userIds.filter(
          (userId) => !existingUserIds.includes(userId)
        );

        if (newUserIds.length > 0) {
          await this.prisma.prismaClient.subscriptionUser.createMany({
            data: newUserIds.map((userId) => ({
              userId,
              subscriptionId: id,
              isPaid: true
            })),
            skipDuplicates: true,
          });
        }
      }

      return subscription;
    }

    // If no userIds provided, just update the subscription
    const updatedSubscription = await this.prisma.prismaClient.subscription.update({
      where: { id },
      data: rest,
    });
    
    // Check if status is being updated to 'paid' without userIds update
    if (rest.status === 'paid' && currentSubscription.status !== 'paid') {
      // Create payment history record
      await this.paymentHistoryService.create({
        subscriptionId: id,
        amount: updatedSubscription.priceTotal,
        paymentMethod: rest.konnectIdPaiment ? 'konnect' : undefined,
        paymentRef: rest.konnectIdPaiment,
        notes: `Payment recorded on ${new Date().toISOString()}`
      });
      
      // Send notification to users associated with this subscription
      try {
        const userSubscriptions = await this.userSubscriptionService.findAll(id);
        const userIds = userSubscriptions.map(us => us.userId);
        
        if (userIds.length > 0) {
          await this.notificationService.addNotifications(
            userIds,
            'subscription',
            id,
            `Le paiement de votre abonnement pour ${updatedSubscription.month}/${updatedSubscription.year} a été effectué avec succès.`,
            'success',
            true,
            'Paiement Effectué'
          );
        }
      } catch (error) {
        console.error(`Error sending payment notifications for subscription ${id}:`, error.message);
      }
    }
    
    return updatedSubscription;
  }

  async remove(id: number) {
    // First check if the subscription exists
    const subscription = await this.prisma.prismaClient.subscription.findUnique({
      where: { id }
    });
    
    if (!subscription) {
      throw new NotFoundException(`Subscription with ID ${id} not found`);
    }
    
    // Get all user subscriptions for this subscription to delete them
    try {
      const userSubscriptions = await this.userSubscriptionService.findAll(id);
      
      // Delete all user subscriptions
      for (const userSub of userSubscriptions) {
        await this.userSubscriptionService.remove(userSub.id);
      }
    } catch (error) {
      console.error(`Error removing user subscriptions for subscription ${id}:`, error.message);
    }
    
    // Then delete the subscription
    return this.prisma.prismaClient.subscription.delete({
      where: { id }
    });
  }

  async getPaidSubscriptionsByUserId(userId: number) {
    if (!userId) {
      throw new Error('User ID is required');
    }
    
    try {
      // Find all paid subscriptions where this user is associated via SubscriptionUser
      const subscriptions = await this.prisma.prismaClient.subscription.findMany({
        where: {
          status: 'paid',
          subscriptionUsers: {
            some: {
              userId: userId,
            }
          }
        },
        include: {
          project: { include: { userProjects: { include: { user: true } } } },
          subscriptionUsers: {
            include: {
              user: true
            },
            where: {
              userId: userId,
            }
          }
        }
      });
      
      return subscriptions;
    } catch (error) {
      console.error(`Error fetching paid subscriptions for user ${userId}:`, error.message);
      throw new Error(`Failed to fetch paid subscriptions for user: ${error.message}`);
    }
  }

  /**
   * Returns project IDs with month and year from paid subscriptions for a specific user
   */
  async getPaidProjectIdsByUserId(userId: number): Promise<{ projectId: number; month: number; year: number }[]> {
    if (!userId) {
      throw new Error('User ID is required');
    }
    
    try {
      // Find all paid subscriptions where this user is associated
      const subscriptions = await this.prisma.prismaClient.subscription.findMany({
        where: {
          status: 'paid',
          subscriptionUsers: {
            some: {
              userId: userId,
            }
          }
        },
        select: {
          projectId: true,
          month: true,
          year: true
        }
      });
      
      // Extract project IDs with month and year
      const projectIds = subscriptions.map(subscription => ({
        projectId: subscription.projectId,
        month: subscription.month,
        year: subscription.year
      }));
      return projectIds;
    } catch (error) {
      console.error(`Error fetching paid project IDs for user ${userId}:`, error.message);
      throw new Error(`Failed to fetch paid project IDs for user: ${error.message}`);
    }
  }

  async printInvoice(id: number): Promise<{ pdfBuffer: Buffer, fileName: string }> {
    try {
      // Find the subscription with project details
      const subscription = await this.prisma.prismaClient.subscription.findUnique({
        where: { id },
        include: {
          project: {
            include: {
              userProjects: {
                include: {
                  user: true
                }
              }
            }
          }
        }
      });
  
      if (!subscription) {
        throw new NotFoundException(`Subscription with ID ${id} not found`);
      }
  
      // Get payment details from Konnect if konnectIdPaiment exists
      let paymentDetails = null;
      if (subscription.konnectIdPaiment) {
        try {
          const response = await axios.get(`https://api.sandbox.konnect.network/api/v2/payments/${subscription.konnectIdPaiment}`, {
            headers: {
              'Accept': 'application/json',
              'x-api-key': process.env.KONNECT_API_KEY // Make sure to add this to your .env file
            }
          });
  
          // The response has a nested 'payment' property that contains all the details
          if (response.data && response.data.payment) {
            paymentDetails = response.data.payment;
            console.log('Payment details fetched successfully:', paymentDetails);
          } else {
            console.log('Unexpected response structure:', response.data);
          }
        } catch (error) {
          console.error('Error fetching Konnect payment details:', error.message);
        }
      }
  
      // Generate unique filename (for Content-Disposition header)
      const fileName = `invoice_${subscription.id}_${Date.now()}.pdf`;
  
      // Create PDF document
      const doc = new PDFDocument({
        size: 'A4',
        margin: 50,
        info: {
          Title: `Facture - ${subscription.project?.name || 'Abonnement'} - ${subscription.month}/${subscription.year}`,
          Author: 'Project PI Construction',
        }
      });
  
      // Collect PDF data in memory buffer instead of writing to file
      const chunks: Buffer[] = [];
      doc.on('data', (chunk) => chunks.push(chunk));
  
      // ========== ENHANCED HEADER DESIGN ==========
      // Modern gradient header background
      doc.rect(0, 0, doc.page.width, 180).fill('#1a365d'); // Deep blue base
      
      // Add subtle gradient effect with overlapping rectangles
      doc.rect(0, 0, doc.page.width, 180).fillOpacity(0.9).fill('#2d5a87');
      doc.rect(0, 140, doc.page.width, 40).fillOpacity(0.7).fill('#2d5a87');
  
      // Reset opacity for text
      doc.fillOpacity(1);
  
      // Company branding section with modern typography
      doc.fillColor('#ffffff')
         .fontSize(28)
         .font('Helvetica-Bold')
         .text('Project PI', 60, 55);
      
      // Elegant subtitle with refined spacing
      doc.fontSize(13)
         .font('Helvetica')
         .fillColor('#e2e8f0')
         .text('Gestion Professionnelle de Construction', 60, 90);
      
      // Contact information with improved hierarchy
      doc.fontSize(11)
         .fillColor('#cbd5e0')
         .text('Tunisie', 60, 115)
         .text('contact@projectpi.com', 60, 130)
         .text('+216 XX XXX XXX', 60, 145);
  
      // Professional invoice details box
      const invoiceBoxX = 380;
      const invoiceBoxY = 45;
      const invoiceBoxWidth = 160;
      const invoiceBoxHeight = 110;
  
      // White invoice info box with shadow effect
      doc.rect(invoiceBoxX - 2, invoiceBoxY - 2, invoiceBoxWidth + 4, invoiceBoxHeight + 4)
         .fillOpacity(0.1)
         .fill('#000000'); // Shadow
      
      doc.rect(invoiceBoxX, invoiceBoxY, invoiceBoxWidth, invoiceBoxHeight)
         .fillOpacity(1)
         .fill('#ffffff');
  
      // Invoice header with accent color
      doc.rect(invoiceBoxX, invoiceBoxY, invoiceBoxWidth, 35)
         .fill('#e53e3e');
  
      doc.fillColor('#ffffff')
         .fontSize(18)
         .font('Helvetica-Bold')
         .text('FACTURE', invoiceBoxX + 15, invoiceBoxY + 12);
  
      // Invoice details with clean typography
      doc.fillColor('#2d3748')
         .fontSize(10)
         .font('Helvetica-Bold')
         .text(`N° ${subscription.id.toString().padStart(6, '0')}`, invoiceBoxX + 15, invoiceBoxY + 50)
         .font('Helvetica')
         .text(`Date: ${new Date().toLocaleDateString('fr-FR')}`, invoiceBoxX + 15, invoiceBoxY + 68)
         .text(`Échéance: ${new Date().toLocaleDateString('fr-FR')}`, invoiceBoxX + 15, invoiceBoxY + 86);
  
      // ========== ENHANCED BILLING SECTION ==========
      const billingTop = 200;
      
      // Client information card with modern styling
      doc.rect(50, billingTop, 240, 120)
         .fillAndStroke('#f7fafc', '#e2e8f0');
      
      // Client header with accent
      doc.rect(50, billingTop, 240, 40)
         .fill('#4299e1');
      
      doc.fillColor('#ffffff')
         .fontSize(14)
         .font('Helvetica-Bold')
         .text('FACTURÉ À', 65, billingTop + 15);
  
      // Find the project owner or first user
      const projectUser = subscription.project?.userProjects?.find(up => up.role === 'owner') || 
                         subscription.project?.userProjects?.[0];
  
      // Client details with improved spacing
      doc.fillColor('#2d3748')
         .fontSize(12)
         .font('Helvetica-Bold');
  
      if (projectUser?.user) {
        doc.text(`${projectUser.user.firstname || ''} ${projectUser.user.lastname || ''}`, 65, billingTop + 55)
           .fontSize(11)
           .font('Helvetica')
           .fillColor('#4a5568')
           .text(`Email: ${projectUser.user.email || ''}`, 65, billingTop + 75)
           .text(`Tel: ${projectUser.user.phone || 'Non specifie'}`, 65, billingTop + 92);
      } else {
        doc.text('Informations client non disponibles', 65, billingTop + 55);
      }
  
      // Project information card
      doc.rect(310, billingTop, 240, 120)
         .fillAndStroke('#f0fff4', '#68d391');
      
      // Project header
      doc.rect(310, billingTop, 240, 40)
         .fill('#48bb78');
      
      doc.fillColor('#ffffff')
         .fontSize(14)
         .font('Helvetica-Bold')
         .text('DÉTAILS DU PROJET', 325, billingTop + 15);
  
      // Project details
      doc.fillColor('#2d3748')
         .fontSize(12)
         .font('Helvetica-Bold')
         .text(`${subscription.project?.name || 'Projet non specifie'}`, 325, billingTop + 55)
         .fontSize(11)
         .font('Helvetica')
         .fillColor('#4a5568')
         .text(`Periode: ${subscription.month}/${subscription.year}`, 325, billingTop + 75)
         .text(`Statut: ${subscription.status || 'N/A'}`, 325, billingTop + 92);
  
      // ========== ENHANCED SERVICES TABLE ==========
      const tableTop = 350;
      
      // Professional table header
      doc.rect(50, tableTop, 500, 45)
         .fill('#2d3748');
      
      doc.fillColor('#ffffff')
         .fontSize(14)
         .font('Helvetica-Bold')
         .text('DESCRIPTION DU SERVICE', 70, tableTop + 18)
         .text('MONTANT', 440, tableTop + 18);
  
      // Initialize variables for payment data
      let paymentAmount = 0;
      let serviceFee = 0;
  
      // Get payment amount and fee from JSON if available
      if (paymentDetails) {
        console.log('Payment details found:', JSON.stringify(paymentDetails));
  
        // Get main payment amount - ensure it's a number and convert from millimes
        if (paymentDetails.amount) {
          paymentAmount = Number(paymentDetails.amount) / 1000; // Convert from millimes to dinars
          console.log('Payment amount set to:', paymentAmount);
        } else {
          console.log('No payment amount found in paymentDetails');
        }
  
        // Get fee from transaction if available
        if (paymentDetails.transactions && paymentDetails.transactions.length > 0) {
          const transaction = paymentDetails.transactions[0];
          console.log('Transaction found:', JSON.stringify(transaction));
  
          if (transaction.totalFee) {
            serviceFee = Number(transaction.totalFee) / 1000; // Convert from millimes to dinars
            console.log('Service fee set to:', serviceFee);
          } else {
            console.log('No totalFee found in transaction');
          }
        } else {
          console.log('No transactions found in paymentDetails');
        }
      } else {
        // Fallback to subscription price if no payment details
        console.log('No payment details found, falling back to subscription price');
        paymentAmount = subscription.price ? parseFloat(subscription.price.toString()) : 0;
      }
  
      // Service line with alternating row colors
      const serviceRowTop = tableTop + 45;
      doc.rect(50, serviceRowTop, 500, 40)
         .fill('#f8fafc');
      
      doc.fillColor('#2d3748')
         .fontSize(12)
         .font('Helvetica')
         .text(`Abonnement mensuel - ${subscription.month}/${subscription.year}`, 70, serviceRowTop + 15)
         .font('Helvetica-Bold')
         .text(`${paymentAmount.toFixed(3)} TND`, 440, serviceRowTop + 15);
  
      // Fee line if payment details exist
      const feeRowTop = serviceRowTop + 40;
      if (paymentDetails && paymentDetails.transactions && paymentDetails.transactions.length > 0) {
        doc.rect(50, feeRowTop, 500, 40)
           .fill('#ffffff');
        
        doc.fillColor('#718096')
           .fontSize(11)
           .font('Helvetica')
           .text('Frais de service et traitement (Konnect)', 70, feeRowTop + 15)
           .font('Helvetica-Bold')
           .text(`${serviceFee.toFixed(3)} TND`, 440, feeRowTop + 15);
      }
  
      // Calculate the total with service fee
      const totalAmount = paymentAmount + serviceFee;
  
      // Professional total section
      const totalTop = (paymentDetails && paymentDetails.transactions && paymentDetails.transactions.length > 0) 
        ? feeRowTop + 50 
        : serviceRowTop + 50;
  
      // Total background with gradient
      doc.rect(300, totalTop, 250, 60)
         .fill('#1a365d');
      
      // Accent border
      doc.rect(300, totalTop, 250, 5)
         .fill('#e53e3e');
  
      // Total text with enhanced styling
      doc.fillColor('#ffffff')
         .fontSize(16)
         .font('Helvetica-Bold')
         .text('TOTAL À PAYER', 320, totalTop + 20)
         .fontSize(20)
         .text(`${totalAmount.toFixed(3)} TND`, 320, totalTop + 38);
  
      // ========== ENHANCED PAYMENT SECTION ==========
      if (paymentDetails) {
        const paymentSectionTop = totalTop + 80;
  
        // Modern payment receipt card
        doc.rect(50, paymentSectionTop, 500, 170)
           .fillAndStroke('#f0fff4', '#48bb78');
  
        // Payment header with icon-style design
        doc.rect(50, paymentSectionTop, 500, 45)
           .fill('#38a169');
  
        doc.fillColor('#ffffff')
           .fontSize(16)
           .font('Helvetica-Bold')
           .text('PAIEMENT CONFIRME', 70, paymentSectionTop + 16);
  
        // Payment grid layout
        const paymentInfoTop = paymentSectionTop + 60;
        
        doc.fillColor('#2d3748')
           .fontSize(11)
           .font('Helvetica-Bold')
           .text('Référence de paiement:', 70, paymentInfoTop)
           .font('Helvetica')
           .fillColor('#4a5568')
           .text(`${paymentDetails.orderId || 'N/A'}`, 70, paymentInfoTop + 15);
  
        doc.fillColor('#2d3748')
           .font('Helvetica-Bold')
           .text('Date de transaction:', 320, paymentInfoTop)
           .font('Helvetica')
           .fillColor('#4a5568')
           .text(`${new Date(paymentDetails.createdAt).toLocaleDateString('fr-FR')}`, 320, paymentInfoTop + 15);
  
        if (paymentDetails.transactions && paymentDetails.transactions.length > 0) {
          const transaction = paymentDetails.transactions[0];
          
          doc.fillColor('#2d3748')
             .font('Helvetica-Bold')
             .text('Méthode de paiement:', 70, paymentInfoTop + 40)
             .font('Helvetica')
             .fillColor('#4a5568')
             .text(transaction.method === 'bank_card' ? 'Carte bancaire' : transaction.method, 70, paymentInfoTop + 55);
  
          if (transaction.extSenderInfo && transaction.extSenderInfo.pan) {
            doc.fillColor('#2d3748')
               .font('Helvetica-Bold')
               .text('Carte utilisée:', 320, paymentInfoTop + 40)
               .font('Helvetica')
               .fillColor('#4a5568')
               .text(`${transaction.extSenderInfo.pan}`, 320, paymentInfoTop + 55);
          }
        }
  
        // Customer info if available
        if (paymentDetails.paymentDetails) {
          const details = paymentDetails.paymentDetails;
          if (details.name || details.email) {
            doc.fillColor('#2d3748')
               .font('Helvetica-Bold')
               .text('Informations client:', 70, paymentInfoTop + 80);
            
            if (details.name) {
              doc.font('Helvetica')
                 .fillColor('#4a5568')
                 .text(`${details.name}`, 70, paymentInfoTop + 95);
            }
            if (details.email) {
              doc.text(`${details.email}`, 320, paymentInfoTop + 95);
            }
          }
        }
  
        // Payment status badge
        doc.rect(420, paymentSectionTop + 105, 100, 25)
           .fill('#38a169');
        
        doc.fillColor('#ffffff')
           .fontSize(12)
           .font('Helvetica-Bold')
           .text('PAYÉ', 460, paymentSectionTop + 112);
      }
  
      // Finalize PDF
      doc.end();
  
      // Return when the PDF is fully generated
      return new Promise((resolve, reject) => {
        doc.on('end', () => {
          // Concatenate all chunks into a single buffer
          const pdfBuffer = Buffer.concat(chunks);
          resolve({
            pdfBuffer,
            fileName
          });
        });
        doc.on('error', reject);
      });
    } catch (error) {
      console.error('Error generating invoice:', error);
      throw error;
    }
  }

  /**
   * Update subscription with payment completion and payment history creation
   * Finds subscription by month, year, and project ID, then updates it with payment info
   * @param subscriptionUpdate Single subscription update data
   * @returns Updated subscription with payment history
   */
  async updateSubscriptionsWithPayment(subscriptionUpdate: {
    userId: number;
    projectId?: number;
    organizationId?: number;
    month: number;
    year: number;
    isPaidComplete: boolean;
    nbStakeholderPaid?: number;
    paymentMethod?: string;
    paymentRef?: string;
    notes?: string;
  }) {
    try {
      // Validate that either projectId or organizationId is provided
      if (!subscriptionUpdate.projectId && !subscriptionUpdate.organizationId) {
        throw new Error('Either projectId or organizationId must be provided');
      }
      
      // Build the where clause based on what's provided
      const whereClause: Record<string, any> = {
        month: subscriptionUpdate.month,
        year: subscriptionUpdate.year
      };
      
      if (subscriptionUpdate.projectId) {
        whereClause.projectId = subscriptionUpdate.projectId;
      }
      
      if (subscriptionUpdate.organizationId) {
        whereClause.organizationId = subscriptionUpdate.organizationId;
      }
      
      // Find the subscription by month, year, and project/organization ID
      const currentSubscription = await this.prisma.prismaClient.subscription.findFirst({
        where: whereClause,
        include: {
          subscriptionUsers: {
            include: {
              user: true
            }
          },
          project: true
        }
      });

      if (!currentSubscription) {
        throw new Error('Subscription not found for the specified project, month, and year');
      }

      // Get config for price calculation
      const config = await this.configService.findFirst();
      const pricePerUser = config.priceSubscription;
      const totalPrice = pricePerUser; // Single user payment

      // Update subscription
      const updatedSubscription = await this.prisma.prismaClient.subscription.update({
        where: { id: currentSubscription.id },
        data: {
          status: subscriptionUpdate.isPaidComplete ? 'paid' : 'pending',
          priceTotal: totalPrice,
          konnectIdPaiment: subscriptionUpdate.paymentRef
        },
        include: {
          project: true,
          subscriptionUsers: {
            include: {
              user: true
            }
          }
        }
      });

      // Update or create subscription user
      const existingSubscriptionUser = await this.prisma.prismaClient.subscriptionUser.findFirst({
        where: {
          subscriptionId: currentSubscription.id,
          userId: subscriptionUpdate.userId
        }
      });

      if (existingSubscriptionUser) {
        // Update existing subscription user
        await this.prisma.prismaClient.subscriptionUser.update({
          where: { id: existingSubscriptionUser.id },
          data: {
            isPaid: subscriptionUpdate.isPaidComplete,
            updatedAt: new Date()
          }
        });
      } else {
        // Create new subscription user
        await this.userSubscriptionService.create({
          userId: subscriptionUpdate.userId,
          subscriptionId: currentSubscription.id,
          isPaid: subscriptionUpdate.isPaidComplete
        });
      }

      // Create payment history if payment is completed
      let paymentHistory = null;
      if (subscriptionUpdate.isPaidComplete) {
        paymentHistory = await this.paymentHistoryService.create({
          subscriptionId: currentSubscription.id,
          amount: totalPrice,
          paymentMethod: subscriptionUpdate.paymentMethod || 'manual',
          paymentRef: subscriptionUpdate.paymentRef,
          notes: subscriptionUpdate.notes || `Payment processed on ${new Date().toISOString()} for ${subscriptionUpdate.month}/${subscriptionUpdate.year}`,
        });

        // Send notification to user
        try {
          await this.notificationService.addNotifications(
            [subscriptionUpdate.userId],
            'subscription',
            currentSubscription.id,
            `Le paiement de votre abonnement pour ${subscriptionUpdate.month}/${subscriptionUpdate.year} a été effectué avec succès.`,
            'success',
            true,
            'Paiement Effectué'
          );
        } catch (notificationError) {
          console.error(`Error sending payment notification for subscription ${currentSubscription.id}:`, notificationError.message);
        }
      }

      // Update stakeholder count in project if projectId is provided
      if (subscriptionUpdate.projectId && subscriptionUpdate.nbStakeholderPaid) {
        await this.prisma.prismaClient.project.update({
          where: { id: subscriptionUpdate.projectId },
          data: {
            stakeholderPaid: {
              increment: subscriptionUpdate.nbStakeholderPaid
            }
          }
        });
      }
      

      return {
        subscription: updatedSubscription,
        paymentHistory,
        stakeholderCountUpdated: subscriptionUpdate.isPaidComplete && currentSubscription.status !== 'paid' && subscriptionUpdate.nbStakeholderPaid ? subscriptionUpdate.nbStakeholderPaid : 0,
        success: true
      };

    } catch (error) {
      console.error(`Error updating subscription for ${subscriptionUpdate.projectId ? 'project ' + subscriptionUpdate.projectId : 'organization ' + subscriptionUpdate.organizationId}, month ${subscriptionUpdate.month}, year ${subscriptionUpdate.year}:`, error);
      throw new Error(`Failed to update subscription: ${error.message}`);
    }
  }

  /**
   * Bulk update subscriptions with payment information
   * @param subscriptionUpdates Array of subscription updates
   * @returns Results of the bulk update operation
   */
  async bulkUpdateSubscriptionsWithPayment(subscriptionUpdates: Array<{
    userIds: number[];
    projectId?: number;
    organizationId?: number;
    month: number;
    year: number;
    isPaidComplete: boolean;
    paymentMethod?: string;
    paymentRef?: string;
    notes?: string;
  }>) {
    const results = {
      success: 0,
      error: 0,
      details: []
    };

    for (const update of subscriptionUpdates) {
      try {
        // Validate that either projectId or organizationId is provided
        if (!update.projectId && !update.organizationId) {
          throw new Error('Either projectId or organizationId must be provided');
        }

        // Build the where clause based on what's provided
        const whereClause: Record<string, any> = {
          month: update.month,
          year: update.year
        };
        
        if (update.projectId) {
          whereClause.projectId = update.projectId;
        }
        
        if (update.organizationId) {
          whereClause.organizationId = update.organizationId;
        }

        // Find the subscription
        const subscription = await this.prisma.prismaClient.subscription.findFirst({
          where: whereClause
        });

        if (!subscription) {
          throw new Error(`Subscription not found for ${update.projectId ? 'project ' + update.projectId : 'organization ' + update.organizationId} in ${update.month}/${update.year}`);
        }

        // Update the subscription status
        const status = update.isPaidComplete ? 'paid' : 'pending';
        const updatedSubscription = await this.prisma.prismaClient.subscription.update({
          where: { id: subscription.id },
          data: {
            status,
            userIds: update.userIds,
            priceTotal: subscription.price * update.userIds.length
          }
        });

        // Update or create subscription users
        if (update.userIds && update.userIds.length > 0) {
          // Delete existing subscription users not in the new list
          await this.prisma.prismaClient.subscriptionUser.deleteMany({
            where: {
              subscriptionId: subscription.id,
              userId: { notIn: update.userIds },
            },
          });

          // Get existing subscription users
          const existingUsers = await this.prisma.prismaClient.subscriptionUser.findMany({
            where: { subscriptionId: subscription.id },
            select: { userId: true },
          });
          const existingUserIds = existingUsers.map((user) => user.userId);
          
          // Update existing subscription users to set isPaid to true if payment is complete
          if (existingUserIds.length > 0 && update.isPaidComplete) {
            await this.prisma.prismaClient.subscriptionUser.updateMany({
              where: { 
                subscriptionId: subscription.id,
                userId: { in: existingUserIds }
              },
              data: { isPaid: true }
            });
          }

          // Create new subscription users for users not already associated
          const newUserIds = update.userIds.filter(
            (userId) => !existingUserIds.includes(userId)
          );

          if (newUserIds.length > 0) {
            await this.prisma.prismaClient.subscriptionUser.createMany({
              data: newUserIds.map((userId) => ({
                userId,
                subscriptionId: subscription.id,
                isPaid: update.isPaidComplete
              })),
              skipDuplicates: true,
            });
          }
        }

        // Create payment history if payment is completed
        let paymentHistory = null;
        if (update.isPaidComplete) {
          paymentHistory = await this.paymentHistoryService.create({
            subscriptionId: subscription.id,
            amount: updatedSubscription.priceTotal,
            paymentMethod: update.paymentMethod || 'manual',
            paymentRef: update.paymentRef,
            notes: update.notes || `Payment processed on ${new Date().toISOString()} for ${update.month}/${update.year}`,
          });

          // Send notification to users
          try {
            await this.notificationService.addNotifications(
              update.userIds,
              'subscription',
              subscription.id,
              `Le paiement de votre abonnement pour ${update.month}/${update.year} a été effectué avec succès.`,
              'success',
              true,
              'Paiement Effectué'
            );
          } catch (notificationError) {
            console.error(`Error sending payment notification for subscription ${subscription.id}:`, notificationError.message);
          }

          // Update stakeholder count in project if projectId is provided
          if (update.projectId) {
            await this.prisma.prismaClient.project.update({
              where: { id: update.projectId },
              data: {
                stakeholderPaid: {
                  increment: update.userIds.length
                }
              }
            });
          }
        }

        results.success++;
        results.details.push({
          subscription: updatedSubscription,
          paymentHistory,
          stakeholderCountUpdated: update.isPaidComplete && update.projectId ? update.userIds.length : 0,
          success: true
        });
      } catch (error) {
        console.error(`Error updating subscription:`, error);
        results.error++;
        results.details.push({
          error: error.message,
          update,
          success: false
        });
      }
    }

    return results;
  }
}
