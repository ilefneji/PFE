import { Controller, Get, Post, Body, Patch, Param, Delete, Req, HttpException, HttpStatus, Res, Query, StreamableFile } from '@nestjs/common';
import { Response } from 'express';
import { Readable } from 'stream';
import { SubscriptionsService } from './subscriptions.service';
import { CreateSubscriptionDto } from './dto/create-subscription.dto';
import { UpdateSubscriptionDto } from './dto/update-subscription.dto';
import { BulkUpdateSubscriptionDto } from './dto/bulk-update-subscription.dto';
import { ApiBearerAuth, ApiTags } from '@nestjs/swagger';
@ApiTags('subscriptions')

@Controller('subscriptions')
export class SubscriptionsController {
  constructor(private readonly subscriptionsService: SubscriptionsService) {}

  @Post()
  @ApiBearerAuth('access-token')
  async create(@Body() createSubscriptionDto: CreateSubscriptionDto, @Res() res) {
    try {
      const project = await this.subscriptionsService.create(createSubscriptionDto);
      return res.status(HttpStatus.OK).json({ statusCode: HttpStatus.OK, id: project, message: "Subscription Created Successfully" });
    } catch (error) {
      throw new HttpException(error.message, HttpStatus.BAD_REQUEST);
    }
  }

  @Get('project')
  @ApiBearerAuth('access-token')
  async findByProject(@Query('projectId') projectId: string, @Query('organizationId') organizationId: string, @Res() res) {
    try {
      const projectIdInt = parseInt(projectId, 10);
      const organizationIdInt = parseInt(organizationId, 10);
      if (isNaN(projectIdInt)) {
        throw new HttpException('Project ID must be a valid number', HttpStatus.BAD_REQUEST);
      }
      
      const subscriptions = await this.subscriptionsService.findSubscriptionsByProject(projectIdInt, organizationIdInt);
      return res.status(HttpStatus.OK).json({ statusCode: HttpStatus.OK, data: subscriptions });
    } catch (error) {
      throw new HttpException(error.message, HttpStatus.BAD_REQUEST);
    }
  }

  @Get('organization/:organizationId')
  @ApiBearerAuth('access-token')
  async findByOrganization(@Param('organizationId') organizationId: string, @Res() res) {
    try {
      const organizationIdInt = parseInt(organizationId, 10);
      
      if (isNaN(organizationIdInt)) {
        throw new HttpException('Organization ID must be a valid number', HttpStatus.BAD_REQUEST);
      }
      
      const subscriptions = await this.subscriptionsService.findSubscriptionsByOrganization(organizationIdInt);
      return res.status(HttpStatus.OK).json({ statusCode: HttpStatus.OK, data: subscriptions });
    } catch (error) {
      throw new HttpException(error.message, HttpStatus.BAD_REQUEST);
    }
  }

  @Get('user')
  @ApiBearerAuth('access-token')
  async findByUser(@Query('userId') userId: string, @Query('organizationId') organizationId: string, @Res() res) {
    try {
      const userIdInt = parseInt(userId, 10);
      const organizationIdInt = parseInt(organizationId, 10);
      
      if (isNaN(userIdInt)) {
        throw new HttpException('User ID must be a valid number', HttpStatus.BAD_REQUEST);
      }
      
      const subscriptions = await this.subscriptionsService.findSubscriptionsByUserID(userIdInt, organizationIdInt);
      return res.status(HttpStatus.OK).json({ statusCode: HttpStatus.OK, data: subscriptions });
    } catch (error) {
      throw new HttpException(error.message, HttpStatus.BAD_REQUEST);
    }
  }

  @Get('user/:userId/paid')
  @ApiBearerAuth('access-token')
  async findPaidByUser(@Param('userId') userId: string, @Res() res) {
    try {
      const userIdInt = parseInt(userId, 10);
      
      if (isNaN(userIdInt)) {
        throw new HttpException('User ID must be a valid number', HttpStatus.BAD_REQUEST);
      }
      
      const paidSubscriptions = await this.subscriptionsService.getPaidSubscriptionsByUserId(userIdInt);
      return res.status(HttpStatus.OK).json({ statusCode: HttpStatus.OK, data: paidSubscriptions });
    } catch (error) {
      throw new HttpException(error.message, HttpStatus.BAD_REQUEST);
    }
  }

  @Get('user/:userId/paid-project-ids')
  @ApiBearerAuth('access-token')
  async findPaidProjectIdsByUser(@Param('userId') userId: string, @Res() res) {
    try {
      const userIdInt = parseInt(userId, 10);
      
      if (isNaN(userIdInt)) {
        throw new HttpException('User ID must be a valid number', HttpStatus.BAD_REQUEST);
      }
      
      const paidProjectIds = await this.subscriptionsService.getPaidProjectIdsByUserId(userIdInt);
      return res.status(HttpStatus.OK).json({ statusCode: HttpStatus.OK, data: paidProjectIds });
    } catch (error) {
      throw new HttpException(error.message, HttpStatus.BAD_REQUEST);
    }
  }

  @Get()
  @ApiBearerAuth('access-token')
  async findAll(
    @Query('projectId') projectId: any, 
    @Query('organizationId') organizationId: any, 
    @Res() res, 
    @Req() req
  ) {
    try {
      const subscriptions = await this.subscriptionsService.findAll(
        projectId ? +projectId : undefined, 
        req['userId'], 
        organizationId ? +organizationId : undefined
      );
      return res.status(HttpStatus.OK).json({ statusCode: HttpStatus.OK, data: subscriptions });
    } catch (error) {
      throw new HttpException(error.message, HttpStatus.BAD_REQUEST);
    }
  }

  @Get(':id')
  @ApiBearerAuth('access-token')
  findOne(@Param('id') id: string) {
    return this.subscriptionsService.findOne(+id);
  }

  @Patch(':id')
  @ApiBearerAuth('access-token')
  update(@Param('id') id: string, @Body() updateSubscriptionDto: UpdateSubscriptionDto) {
    return this.subscriptionsService.update(+id, updateSubscriptionDto);
  }

  @Delete(':id')
  @ApiBearerAuth('access-token')
  remove(@Param('id') id: string) {
    return this.subscriptionsService.remove(+id);
  }

  @Get(':id/invoice')
  @ApiBearerAuth('access-token')
  async printInvoice(@Param('id') id: string, @Res({ passthrough: true }) res: Response) {
    try {
      const { pdfBuffer, fileName } = await this.subscriptionsService.printInvoice(+id);
      
      // Set response headers for PDF download
      res.set({
        'Content-Type': 'application/pdf',
        'Content-Disposition': `attachment; filename="${fileName}"`,
      });
      
      // Create a readable stream from the buffer
      const stream = Readable.from(pdfBuffer);
      
      // Return the buffer as a streamable response
      return new StreamableFile(stream);
    } catch (error) {
      throw new HttpException(
        error.message || 'Failed to generate invoice', 
        error.status || HttpStatus.INTERNAL_SERVER_ERROR
      );
    }
  }

  @Post('update-payment-for-user')
  @ApiBearerAuth('access-token')
  async updateSubscriptionsWithPayment(@Body() updateDto: BulkUpdateSubscriptionDto, @Res() res) {
    try {
      const result = await this.subscriptionsService.updateSubscriptionsWithPayment(
        updateDto
      );
      
      return res.status(HttpStatus.OK).json({
        statusCode: HttpStatus.OK,
        message: 'Subscription payment updated successfully',
        data: result
      });
    } catch (error) {
      throw new HttpException(
        error.message || 'Failed to update subscription payment',
        error.status || HttpStatus.BAD_REQUEST
      );
    }
  }

  @Post('bulk-update-payment')
  @ApiBearerAuth('access-token')
  async bulkUpdateSubscriptionsWithPayment(@Body() updateDtos: Array<{
    userIds: number[];
    projectId?: number;
    organizationId?: number;
    month: number;
    year: number;
    isPaidComplete: boolean;
    paymentMethod?: string;
    paymentRef?: string;
    notes?: string;
  }>, @Res() res) {
    try {
      const result = await this.subscriptionsService.bulkUpdateSubscriptionsWithPayment(updateDtos);
      
      return res.status(HttpStatus.OK).json({
        statusCode: HttpStatus.OK,
        message: 'Bulk subscription payments updated successfully',
        data: result
      });
    } catch (error) {
      throw new HttpException(
        error.message || 'Failed to update subscription payments',
        error.status || HttpStatus.BAD_REQUEST
      );
    }
  }
}
