import { IsNotEmpty, IsNumber, IsString } from 'class-validator';
import { ApiProperty } from '@nestjs/swagger';

export class CreateObjectionDto {
  @ApiProperty({ description: 'The objection text' })
  @IsNotEmpty()
  @IsString()
  objection: string;


  @ApiProperty({ description: 'ID of the user creating the objection' })
  @IsNotEmpty()
  @IsNumber()
  userId: number;

  @ApiProperty({ description: 'ID of the PV this objection belongs to' })
  @IsNotEmpty()
  @IsNumber()
  pvId: number;
}
