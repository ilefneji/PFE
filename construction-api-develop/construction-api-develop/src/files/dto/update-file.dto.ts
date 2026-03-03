import { ApiProperty, PartialType } from '@nestjs/swagger';
import { CreateFileDto } from './create-file.dto';
import { IsOptional, IsString } from 'class-validator';

export class UpdateFileDto extends PartialType(CreateFileDto) {
    @ApiProperty({
        description: 'New name of the folder (optional)',
        example: 'Updated Documents',
        required: false,
      })
      @IsOptional()
      @IsString()
      name?: string;
}
