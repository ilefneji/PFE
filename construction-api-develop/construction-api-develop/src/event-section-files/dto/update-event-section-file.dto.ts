import { PartialType } from '@nestjs/swagger';
import { CreateEventSectionFileDto } from './create-event-section-file.dto';

export class UpdateEventSectionFileDto extends PartialType(CreateEventSectionFileDto) {}
