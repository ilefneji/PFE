import { ApiProperty } from '@nestjs/swagger';

export class CreateMarkerDto {

  @ApiProperty({
    description: 'Page number where the marker is located',
    example: 1,
    minimum: 1
  })
  pageNumber: number;

  @ApiProperty({
    description: 'X position of the marker',
    example: 0.06763,
    minimum: 0,
    maximum: 1
  })
  positionX: number;

  @ApiProperty({
    description: 'Y position of the marker',
    example: 0.159562,
    minimum: 0,
    maximum: 1
  })
  positionY: number;

  @ApiProperty({
    description: 'Priority level of the marker',
    example: 'high',
  })
  priority: string;
}
