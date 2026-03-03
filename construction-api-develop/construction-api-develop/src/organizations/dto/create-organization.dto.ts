import { ApiProperty } from '@nestjs/swagger';
import { IsNotEmpty, IsString, Matches } from 'class-validator';

export class CreateOrganizationDto {
    @ApiProperty()
    @IsNotEmpty()
    @IsString()
    @Matches(/^(?!\s+$).*$/, { message: 'Name cannot be only spaces' })
    name: string;
}
