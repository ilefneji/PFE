import { Controller, Get, Post, Body, Patch, Param, Delete, Put } from '@nestjs/common';
import { ApiTags, ApiOperation, ApiResponse, ApiBody } from '@nestjs/swagger';
import { ConfigService } from './config.service';
import { CreateConfigDto } from './dto/create-config.dto';
import { UpdateConfigDto } from './dto/update-config.dto';
import { Config } from './entities/config.entity';

@ApiTags('config')
@Controller('config')
export class ConfigController {
  constructor(private readonly configService: ConfigService) {}

  @Post()
  @ApiOperation({ summary: 'Create a new config' })
  @ApiResponse({ status: 201, description: 'The config has been successfully created.', type: Config })
  create(@Body() createConfigDto: CreateConfigDto) {
    return this.configService.create(createConfigDto);
  }

  @Get()
  @ApiOperation({ summary: 'Get all configuration settings' })
  @ApiResponse({ status: 200, description: 'Returns all configuration settings' })
  findAll() {
    return this.configService.findAll();
  }

  @Get('default')
  @ApiOperation({ summary: 'Get default configuration' })
  @ApiResponse({ status: 200, description: 'Returns the default configuration' })
  findDefault() {
    return this.configService.findFirst();
  }

  @Put('price-subscription')
  @ApiOperation({ summary: 'Update default price subscription value' })
  @ApiResponse({ status: 200, description: 'Price subscription value updated successfully' })
  @ApiBody({ type: CreateConfigDto, description: 'New price subscription value' })
  async updatePriceSubscription(@Body() updateDto: CreateConfigDto) {
    const config = await this.configService.findFirst();
    return this.configService.update(config.id, { priceSubscription: updateDto.priceSubscription });
  }

  @Get(':id')
  @ApiOperation({ summary: 'Get configuration by ID' })
  @ApiResponse({ status: 200, description: 'Returns the configuration by ID' })
  @ApiResponse({ status: 404, description: 'Configuration not found' })
  findOne(@Param('id') id: string) {
    return this.configService.findOne(+id);
  }

  @Patch(':id')
  @ApiOperation({ summary: 'Update a config' })
  @ApiResponse({ status: 200, description: 'The config has been successfully updated.', type: Config })
  @ApiResponse({ status: 404, description: 'Config not found' })
  update(@Param('id') id: string, @Body() updateConfigDto: UpdateConfigDto) {
    return this.configService.update(+id, updateConfigDto);
  }

  @Delete(':id')
  @ApiOperation({ summary: 'Delete a config' })
  @ApiResponse({ status: 200, description: 'The config has been successfully deleted.', type: Config })
  @ApiResponse({ status: 404, description: 'Config not found' })
  remove(@Param('id') id: string) {
    return this.configService.remove(+id);
  }
}
