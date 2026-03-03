import { IsNotEmpty, IsNumber, IsString } from 'class-validator';

export class CreateObjectionDto {
  @IsNotEmpty()
  @IsString()
  objection: string;

  @IsNotEmpty()
  @IsNumber()
  userId: number;

  @IsNotEmpty()
  @IsNumber()
  pvId: number;
}
