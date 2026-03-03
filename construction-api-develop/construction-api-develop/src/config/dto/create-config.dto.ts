import { ApiProperty } from '@nestjs/swagger';
import { IsNumber, IsOptional } from 'class-validator';

export class CreateConfigDto {
  @ApiProperty({ example: 10, description: 'Price subscription default value' })
  @IsNumber()
  @IsOptional()
  priceSubscription?: number;
}
