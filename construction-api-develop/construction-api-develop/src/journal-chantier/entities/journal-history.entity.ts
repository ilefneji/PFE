import { ApiProperty } from '@nestjs/swagger';

export class JournalHistory {
  @ApiProperty({ description: 'Unique identifier' })
  id: string;

  @ApiProperty({ description: 'Journal ID' })
  journalId: string;

  @ApiProperty({ description: 'User ID who made the change' })
  userId: number;

  @ApiProperty({ description: 'Action performed (created, updated, deleted)' })
  action: string;

  @ApiProperty({ description: 'Changes made in JSON format' })
  changes: Record<string, any>;

  @ApiProperty({ description: 'Timestamp of the change' })
  timestamp: Date;
}
