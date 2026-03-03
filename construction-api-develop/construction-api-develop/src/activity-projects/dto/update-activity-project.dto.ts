import { PartialType } from '@nestjs/swagger';
import { CreateActivityProjectDto } from './create-activity-project.dto';

export class UpdateActivityProjectDto extends PartialType(CreateActivityProjectDto) {}
