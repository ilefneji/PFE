import { PartialType } from '@nestjs/swagger';
import { CreateEventActivityDto } from './create-event-activity.dto';

export class UpdateEventActivityDto extends PartialType(CreateEventActivityDto) {}
