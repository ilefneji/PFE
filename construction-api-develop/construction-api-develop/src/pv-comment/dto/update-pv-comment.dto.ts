import { PartialType } from '@nestjs/swagger';
import { CreatePvCommentDto } from './create-pv-comment.dto';

export class UpdatePvCommentDto extends PartialType(CreatePvCommentDto) {}
