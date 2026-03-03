import { ApiProperty } from '@nestjs/swagger';
import { IsNotEmpty, IsString, Matches } from 'class-validator';

export class CreateEventSectionDto {
  @ApiProperty()
  @IsNotEmpty()
  @IsString()
  @Matches(/^(?!\s+$).*$/, { message: 'Name cannot be only spaces' })
  name: string;

  @ApiProperty({ required: false })
  @IsString()
  @Matches(/^(?!\s+$).*$/, { message: 'Description cannot be only spaces' })
  description: string;

  @ApiProperty({ type: [Number], required: false })
  listIdEventItems : number[];

  @ApiProperty({ type: [Number], required: false })
  listIdEventSectionFiles: number[];

}