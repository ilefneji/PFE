import { ApiProperty } from '@nestjs/swagger';
import { IsNumber, IsBoolean, IsOptional, IsString, IsArray, ValidateIf } from 'class-validator';

export class BulkUpdateSubscriptionDto {
  @ApiProperty({ description: 'User ID for the subscription payment' })
  @IsNumber()
  userId: number;

  @ApiProperty({ description: 'Project ID to find the subscription', required: false })
  @IsOptional()
  @IsNumber()
  @ValidateIf((o) => !o.organizationId)
  projectId?: number;

  @ApiProperty({ description: 'Organization ID to find the subscription', required: false })
  @IsOptional()
  @IsNumber()
  @ValidateIf((o) => !o.projectId)
  organizationId?: number;

  @ApiProperty({ description: 'Month to find the subscription' })
  @IsNumber()
  month: number;

  @ApiProperty({ description: 'Year to find the subscription' })
  @IsNumber()
  year: number;

  @ApiProperty({ description: 'Whether to mark the subscription as paid' })
  @IsBoolean()
  isPaidComplete: boolean;

  @ApiProperty({ description: 'Number of stakeholders to add to the project count', required: false })
  @IsOptional()
  @IsNumber()
  nbStakeholderPaid?: number;

  @ApiProperty({ description: 'Payment method used', required: false })
  @IsOptional()
  @IsString()
  paymentMethod?: string;

  @ApiProperty({ description: 'Payment reference or transaction ID', required: false })
  @IsOptional()
  @IsString()
  paymentRef?: string;

  @ApiProperty({ description: 'Additional notes about the payment', required: false })
  @IsOptional()
  @IsString()
  notes?: string;
}
