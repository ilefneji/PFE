import { ApiProperty } from '@nestjs/swagger';
import { JournalChantier } from '../entities/journal-chantier.entity';
import { JournalHistory } from '../entities/journal-history.entity';

export class JournalWithHistoryDto extends JournalChantier {
  @ApiProperty({ description: 'Journal history entries', type: [JournalHistory] })
  history: JournalHistory[];
}
