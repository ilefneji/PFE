import { Controller, Get, Param, ParseIntPipe, Query } from '@nestjs/common';
import { ApiOperation, ApiParam, ApiQuery, ApiResponse, ApiTags } from '@nestjs/swagger';
import { PaymentHistoryService } from './payment-history.service';
import { PaymentHistory } from './entities/payment-history.entity';

@ApiTags('payment-history')
@Controller('payment-history')
export class PaymentHistoryController {
  constructor(private readonly paymentHistoryService: PaymentHistoryService) {}

  @Get()
  @ApiOperation({ 
    summary: 'Get all payment history records',
    description: 'Retrieves a list of all payment history records with detailed subscription and project information'
  })
  @ApiResponse({ 
    status: 200, 
    description: 'Returns all payment history records with related subscription, project, and user details', 
    type: [PaymentHistory] 
  })
  findAll() {
    return this.paymentHistoryService.findAll();
  }

  @Get(':id')
  @ApiOperation({ 
    summary: 'Get payment history by ID',
    description: 'Retrieves a specific payment history record by its ID with detailed information'
  })
  @ApiParam({ name: 'id', description: 'Payment history ID', type: 'number' })
  @ApiResponse({ 
    status: 200, 
    description: 'Returns the payment history record with related subscription, project, and user details', 
    type: PaymentHistory 
  })
  @ApiResponse({ status: 404, description: 'Payment history record not found' })
  findOne(@Param('id', ParseIntPipe) id: number) {
    return this.paymentHistoryService.findOne(id);
  }

  @Get('subscription/:subscriptionId')
  @ApiOperation({ 
    summary: 'Get payment history for a specific subscription',
    description: 'Retrieves all payment history records for a given subscription ID with detailed information'
  })
  @ApiParam({ name: 'subscriptionId', description: 'Subscription ID', type: 'number' })
  @ApiResponse({ 
    status: 200, 
    description: 'Returns all payment history records for the subscription with related project and user details', 
    type: [PaymentHistory] 
  })
  findBySubscriptionId(@Param('subscriptionId', ParseIntPipe) subscriptionId: number) {
    return this.paymentHistoryService.findBySubscriptionId(subscriptionId);
  }
}
