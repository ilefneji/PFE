import { ApiProperty } from '@nestjs/swagger';
import { IsInt, IsNotEmpty, Min, IsOptional } from 'class-validator';

export class CreateSubscriptionCodeDto {
  @ApiProperty({
    description: 'The ID of the project',
    example: 1,
  })
  @IsNotEmpty()
  @IsInt()
  projectId: number;

  @ApiProperty({
    description: 'The number of members allowed by this subscription code',
    example: 5,
  })
  @IsNotEmpty()
  @IsInt()
  @Min(1)
  numberOfMembers: number;
  
  @ApiProperty({
    description: 'Maximum number of times this code can be used (optional)',
    example: 10,
    required: false,
  })
  @IsOptional()
  @IsInt()
  @Min(1)
  maxUses?: number;
}
