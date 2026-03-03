import { ApiProperty } from '@nestjs/swagger';

class SubscriptionUser {
  @ApiProperty({ description: 'Unique identifier for the subscription user' })
  id: number;

  @ApiProperty({ description: 'User ID' })
  userId: number;

  @ApiProperty({ description: 'Subscription ID' })
  subscriptionId: number;

  @ApiProperty({ description: 'Whether the user has paid' })
  isPaid: boolean;

  @ApiProperty({ description: 'User details', type: 'object' })
  user?: any; // Will contain user details when included
}

class Subscription {
  @ApiProperty({ description: 'Unique identifier for the subscription' })
  id: number;

  @ApiProperty({ description: 'Project ID' })
  projectId?: number;

  @ApiProperty({ description: 'Month of the subscription' })
  month: number;

  @ApiProperty({ description: 'Price per user' })
  price: number;

  @ApiProperty({ description: 'Total price for all users' })
  priceTotal: number;

  @ApiProperty({ description: 'Year of the subscription' })
  year: number;

  @ApiProperty({ description: 'Status of the subscription (paid, unpaid)' })
  status?: string;

  @ApiProperty({ description: 'Konnect payment ID if applicable' })
  konnectIdPaiment?: string;

  @ApiProperty({ description: 'List of user IDs' })
  userIds: number[];

  @ApiProperty({ description: 'Project details', type: 'object' })
  project?: any; // Will contain project details when included

  @ApiProperty({ description: 'Subscription users', type: [SubscriptionUser] })
  subscriptionUsers?: SubscriptionUser[];
}

export class PaymentHistory {
  @ApiProperty({ description: 'Unique identifier for the payment history record' })
  id: number;

  @ApiProperty({ description: 'ID of the subscription this payment is for' })
  subscriptionId: number;

  @ApiProperty({ description: 'Payment amount' })
  amount: number;

  @ApiProperty({ description: 'Date when payment was made' })
  paymentDate: Date;

  @ApiProperty({ description: 'Payment method used (e.g., konnect, bank_transfer)' })
  paymentMethod?: string;

  @ApiProperty({ description: 'Payment reference or transaction ID' })
  paymentRef?: string;

  @ApiProperty({ description: 'Additional notes about the payment' })
  notes?: string;

  @ApiProperty({ description: 'Record creation timestamp' })
  createdAt: Date;

  @ApiProperty({ description: 'Record last update timestamp' })
  updatedAt: Date;

  @ApiProperty({ description: 'Subscription details', type: Subscription })
  subscription?: Subscription;
}
