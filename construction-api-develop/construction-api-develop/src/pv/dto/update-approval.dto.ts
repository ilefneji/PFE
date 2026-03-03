import { ApiProperty } from '@nestjs/swagger';
import { IsBoolean, IsNotEmpty } from 'class-validator';

export class UpdateApprovalDto {
  @IsBoolean()
  @ApiProperty()

  @IsNotEmpty()
  approved: boolean;
}
