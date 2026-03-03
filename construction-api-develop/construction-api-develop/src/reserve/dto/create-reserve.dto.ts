import { ApiProperty } from '@nestjs/swagger';
import { CreateMarkerDto } from './create-marker.dto';
import { IsString, IsArray, IsNumber, ValidateNested } from 'class-validator';
import { Type } from 'class-transformer';

export class CreateReserveDto {
  @ApiProperty({ description: 'Name of the reserve' })
  @IsString()
  nom: string;

  @ApiProperty({ description: 'Localisation of the reserve', required: false })
  @IsString()
  localisation?: string;

  @ApiProperty({ description: 'Project ID' })
  @IsNumber()
  projectId: number;

  @ApiProperty({ description: 'User ID' })
  @IsNumber()
  userId: number;

  @ApiProperty({ description: 'Declaration of the reserve' })
  @IsString()
  declaration: string;

  @ApiProperty({ description: 'Priority level' })
  @IsString()
  priority: string;

  @ApiProperty({ description: 'List of image URLs or identifiers' })
  @IsArray()
  @IsNumber({}, { each: true })
  images: number[];

  @ApiProperty({ description: 'List of markers associated with the reserve', type: [CreateMarkerDto] })
  @IsArray()
  @ValidateNested({ each: true })
  @Type(() => CreateMarkerDto)
  markers: CreateMarkerDto[];

  @ApiProperty({ description: 'File plan ID', required: false })
  @IsNumber()
  idFilePlan?: number;
}
