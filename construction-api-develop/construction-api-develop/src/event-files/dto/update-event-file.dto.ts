import { PartialType } from '@nestjs/swagger';
import { CreateEventFileDto } from './create-event-file.dto';

export class UpdateEventFileDto extends PartialType(CreateEventFileDto) {}
