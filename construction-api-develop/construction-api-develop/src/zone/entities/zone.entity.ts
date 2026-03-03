import { ApiProperty } from '@nestjs/swagger';

export class Zone {
  @ApiProperty({ description: 'Zone ID' })
  id: number;

  @ApiProperty({ description: 'Zone name' })
  name: string;

  @ApiProperty({ description: 'Zone description', required: false })
  description?: string;

  @ApiProperty({ description: 'File ID', required: false })
  fileId?: number;

  @ApiProperty({ description: 'Project ID' })
  projectId: number;

  @ApiProperty({ description: 'Creation date' })
  createdAt: Date;

  @ApiProperty({ description: 'Last update date' })
  updatedAt: Date;
}
