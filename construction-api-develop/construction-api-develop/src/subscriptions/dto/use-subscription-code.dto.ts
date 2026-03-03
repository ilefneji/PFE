import { ApiProperty } from '@nestjs/swagger';
import { IsString, IsNotEmpty } from 'class-validator';

export class UseSubscriptionCodeDto {
  @ApiProperty({
    description: 'The subscription code to use',
    example: 'ABC123XYZ456',
  })
  @IsString()
  @IsNotEmpty()
  code: string;
}
