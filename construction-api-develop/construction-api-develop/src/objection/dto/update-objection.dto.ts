import { PartialType } from '@nestjs/swagger';
import { CreateObjectionDto } from './create-objection.dto';

export class UpdateObjectionDto extends PartialType(CreateObjectionDto) {}
