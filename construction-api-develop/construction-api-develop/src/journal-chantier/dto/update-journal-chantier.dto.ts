import { PartialType } from '@nestjs/swagger';
import { CreateJournalChantierDto } from './create-journal-chantier.dto';

export class UpdateJournalChantierDto extends PartialType(CreateJournalChantierDto) {}