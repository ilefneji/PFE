import { PartialType } from '@nestjs/swagger';
import { CreateActivityFamilyDto } from './create-activity-family.dto';

export class UpdateActivityFamilyDto extends PartialType(CreateActivityFamilyDto) {}
