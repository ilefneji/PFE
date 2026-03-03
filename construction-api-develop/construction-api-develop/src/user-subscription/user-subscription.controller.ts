import { Controller, Get, Post, Body, Patch, Param, Delete, Query, Put } from '@nestjs/common';
import { UserSubscriptionService } from './user-subscription.service';
import { CreateUserSubscriptionDto } from './dto/create-user-subscription.dto';
import { UpdateUserSubscriptionDto } from './dto/update-user-subscription.dto';
import { ApiTags, ApiOperation, ApiParam, ApiQuery, ApiBody } from '@nestjs/swagger';

@ApiTags('user-subscription')
@Controller('user-subscription')
export class UserSubscriptionController {
  constructor(private readonly userSubscriptionService: UserSubscriptionService) {}

  @Post()
  @ApiOperation({ summary: 'Create a new user subscription' })
  create(@Body() createUserSubscriptionDto: CreateUserSubscriptionDto) {
    return this.userSubscriptionService.create(createUserSubscriptionDto);
  }

  @Get()
  @ApiOperation({ summary: 'Find all user subscriptions with optional filtering' })
  @ApiQuery({ name: 'subscriptionId', required: false, type: Number })
  @ApiQuery({ name: 'userId', required: false, type: Number })
  findAll(
    @Query('subscriptionId') subscriptionId?: string,
    @Query('userId') userId?: string
  ) {
    return this.userSubscriptionService.findAll(
      subscriptionId ? +subscriptionId : undefined,
      userId ? +userId : undefined
    );
  }

  @Get(':id')
  @ApiOperation({ summary: 'Find one user subscription by ID' })
  @ApiParam({ name: 'id', type: Number })
  findOne(@Param('id') id: string) {
    return this.userSubscriptionService.findOne(+id);
  }

  @Get('user/:userId/subscription/:subscriptionId')
  @ApiOperation({ summary: 'Find user subscription by user ID and subscription ID' })
  @ApiParam({ name: 'userId', type: Number })
  @ApiParam({ name: 'subscriptionId', type: Number })
  findByUserAndSubscription(
    @Param('userId') userId: string,
    @Param('subscriptionId') subscriptionId: string
  ) {
    return this.userSubscriptionService.findByUserAndSubscription(+userId, +subscriptionId);
  }

  @Patch(':id')
  @ApiOperation({ summary: 'Update a user subscription by ID' })
  @ApiParam({ name: 'id', type: Number })
  update(@Param('id') id: string, @Body() updateUserSubscriptionDto: UpdateUserSubscriptionDto) {
    return this.userSubscriptionService.update(+id, updateUserSubscriptionDto);
  }

  @Put('payment-status')
  @ApiOperation({ summary: 'Update payment status for a user subscription' })
  @ApiBody({
    schema: {
      type: 'object',
      properties: {
        userId: { type: 'number' },
        subscriptionId: { type: 'number' },
        isPaid: { type: 'boolean' }
      },
      required: ['userId', 'subscriptionId', 'isPaid']
    }
  })
  updatePaymentStatus(
    @Body('userId') userId: number,
    @Body('subscriptionId') subscriptionId: number,
    @Body('isPaid') isPaid: boolean
  ) {
    return this.userSubscriptionService.updatePaymentStatus(userId, subscriptionId, isPaid);
  }

  @Delete(':id')
  @ApiOperation({ summary: 'Remove a user subscription by ID' })
  @ApiParam({ name: 'id', type: Number })
  remove(@Param('id') id: string) {
    return this.userSubscriptionService.remove(+id);
  }
}
