import { PartialType } from '@nestjs/swagger';
import { CreateActivityTaskControlStatusDto } from './create-activity-task-control-status.dto';

export class UpdateActivityTaskControlStatusDto extends PartialType(CreateActivityTaskControlStatusDto) {}
