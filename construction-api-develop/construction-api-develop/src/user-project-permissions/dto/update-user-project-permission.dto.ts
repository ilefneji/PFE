import { PartialType } from '@nestjs/swagger';
import { CreateUserProjectPermissionDto } from './create-user-project-permission.dto';

export class UpdateUserProjectPermissionDto extends PartialType(CreateUserProjectPermissionDto) {}
