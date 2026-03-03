import { ApiProperty } from '@nestjs/swagger';
import { IsNotEmpty, IsString, Matches } from 'class-validator';


export class CreateDefectDto {
  @ApiProperty()
  @IsNotEmpty()
  @IsString()
  @Matches(/^(?!\s+$).*$/, { message: 'Name cannot be only spaces' })
  name: string;

  @ApiProperty({ required: false })
  @IsString()
  @Matches(/^(?!\s+$).*$/, { message: 'Description cannot be only spaces' })
  description: string;

  @ApiProperty({ required: false })
  @IsString()
  @Matches(/^(?!\s+$).*$/, { message: 'Description cannot be only spaces' })
  status: string;

  @ApiProperty({ required: false })
  eventId: number;

  @ApiProperty({ required: false })
  listIdFiles : number[];

  @ApiProperty({ required: false })
  listIdActivities : number[];

  @ApiProperty({ required: false })
  listIdUsers : number[];

}
