import { ApiProperty } from '@nestjs/swagger';
import { IsNumber, IsOptional, IsString } from 'class-validator';

export class CreatePaymentHistoryDto {
  @ApiProperty({ description: 'ID of the subscription this payment is for' })
  @IsNumber()
  subscriptionId: number;

  @ApiProperty({ description: 'Payment amount' })
  @IsNumber()
  amount: number;

  @ApiProperty({ description: 'Payment method used (e.g., konnect, bank_transfer)', required: false })
  @IsString()
  @IsOptional()
  paymentMethod?: string;

  @ApiProperty({ description: 'Payment reference or transaction ID', required: false })
  @IsString()
  @IsOptional()
  paymentRef?: string;

  @ApiProperty({ description: 'Additional notes about the payment', required: false })
  @IsString()
  @IsOptional()
  notes?: string;
}
