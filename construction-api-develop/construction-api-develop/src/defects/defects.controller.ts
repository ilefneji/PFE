import { Controller, Get, Post, Body, Patch, Param, Delete, Req, HttpException, HttpStatus, Res } from '@nestjs/common';
import { DefectsService } from './defects.service';
import { CreateDefectDto } from './dto/create-defect.dto';
import { UpdateDefectDto } from './dto/update-defect.dto';
import { ApiBearerAuth, ApiParam, ApiTags } from '@nestjs/swagger';
@ApiTags('defects')
@Controller('defects')
export class DefectsController {
  constructor(private readonly defectsService: DefectsService) {}

  @Post()
  @ApiBearerAuth('access-token')
  async create(@Body() createDefectDto: CreateDefectDto, @Req() req, @Res() res) {
    try {
      const defect = await this.defectsService.create(createDefectDto, req['userId']);
      return res.status(HttpStatus.OK).json({ statusCode: HttpStatus.OK, id: defect, message: "Defect Created Successfully" });
    } catch (error) {
      throw new HttpException(error.message, HttpStatus.BAD_REQUEST);
    }
  }

  @Get("/all/:parentId")
  @ApiBearerAuth('access-token')
  async findAll(@Param('parentId') parentId: string, @Req() req, @Res() res) {
    try {
      const defects = await this.defectsService.findAll( req['userId'], +parentId);
      return res.status(HttpStatus.OK).json({ statusCode: HttpStatus.OK, data: defects });
    } catch (error) {
      throw new HttpException(error.message, HttpStatus.BAD_REQUEST);
    }
  }

  @Get(':id')
  @ApiBearerAuth('access-token')
  async findOne(@Param('id') id: string, @Res() res) {
    try {
      const defect = await this.defectsService.findOne(+id);
      return res.status(HttpStatus.OK).json({ statusCode: HttpStatus.OK, data: defect });
    } catch (error) {
      throw new HttpException(error.message, HttpStatus.BAD_REQUEST);
    }
  }

  @Patch(':id')
  @ApiBearerAuth('access-token')
  async update(@Param('id') id: string, @Body() updateDefectDto: UpdateDefectDto, @Req() req, @Res() res) {
    try {
      const defect = await this.defectsService.update(+id, updateDefectDto);
      return res.status(HttpStatus.OK).json({ statusCode: HttpStatus.OK, id: defect });
    } catch (error) {
      throw new HttpException(error.message, HttpStatus.BAD_REQUEST);
    }
  }

  @Delete(':id')
  @ApiBearerAuth('access-token')
  async remove(@Param('id') id: string, @Req() req, @Res() res) {
    try {
      const defect = await this.defectsService.remove(+id);
      return res.status(HttpStatus.OK).json({ statusCode: HttpStatus.OK, id: defect });
    } catch (error) {
      throw new HttpException(error.message, HttpStatus.BAD_REQUEST);
    }
  }
}
