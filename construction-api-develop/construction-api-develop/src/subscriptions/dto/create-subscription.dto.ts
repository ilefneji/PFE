import { ApiProperty } from '@nestjs/swagger';

export class CreateSubscriptionDto {
  @ApiProperty({ required: false })
  projectId?: number;

  @ApiProperty({ required: false })
  organizationId?: number;

  @ApiProperty()
  month: number;

  @ApiProperty()
  price: number;
  
  @ApiProperty()
  year: number;
  
  @ApiProperty()
  status: string;

  @ApiProperty({ required: false })
  konnectIdPaiment?: string;

  @ApiProperty({ type: [Number], required: false, description: 'List of user IDs ' })
  userIds?: number[];
}
