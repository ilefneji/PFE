import { IsBoolean, IsEnum, IsNotEmpty } from 'class-validator';
import { ApiProperty } from '@nestjs/swagger';

export class UpdatePVUserDto {
  @IsBoolean()
  @IsNotEmpty()
  @ApiProperty({ description: 'Approval status of the user', example: true })
  approved: boolean;

  @IsNotEmpty()
  @ApiProperty({
    description: 'User status (PRESENT or ABSENT)',
  })
  statut: string;
}
