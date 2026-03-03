import { PartialType } from '@nestjs/swagger';
import { CreatePvcommentuserDto } from './create-pvcommentuser.dto';

export class UpdatePvcommentuserDto extends PartialType(CreatePvcommentuserDto) {}
