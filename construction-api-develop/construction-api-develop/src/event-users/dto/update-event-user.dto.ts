import { PartialType } from '@nestjs/swagger';
import { CreateEventUserDto } from './create-event-user.dto';

export class UpdateEventUserDto extends PartialType(CreateEventUserDto) {}
