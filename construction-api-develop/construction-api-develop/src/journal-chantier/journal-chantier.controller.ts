import {
  Controller,
  Get,
  Post,
  Body,
  Patch,
  Param,
  ParseIntPipe,
  HttpException,
  HttpStatus,
  UseGuards,
} from '@nestjs/common';
import { ApiTags, ApiOperation, ApiParam, ApiBody } from '@nestjs/swagger';
//journal-chantier.controller.ts
import { User as UserDecorator } from '../common/decorators/user.decorator';
import { JwtAuthGuard } from '../auth/jwt-auth.guard';
import {
  JournalChantierService,
  ORG_ALLOWED_FIELDS,
  normalizeOrgType,
} from './journal-chantier.service'; import { CreateJournalChantierDto } from './dto/create-journal-chantier.dto';
import { UpdateJournalChantierDto } from './dto/update-journal-chantier.dto';

@ApiTags('journal-chantier')
@Controller('journal-chantier')
export class JournalChantierController {
  constructor(private readonly journalChantierService: JournalChantierService) { }

  @UseGuards(JwtAuthGuard)
  @Post('project/:projectId')
  @ApiOperation({ summary: 'Create a new journal entry for a project' })
  @ApiParam({ name: 'projectId', description: 'Project ID', type: 'number' })
  @ApiBody({ type: CreateJournalChantierDto })
  async create(
    @Param('projectId', ParseIntPipe) projectId: number,
    @Body() dto: CreateJournalChantierDto,
    @UserDecorator() user: any,
  ) {
    const userId = user?.id ?? user?.userId ?? user?.user?.id;
    if (!userId) {
      throw new HttpException('Utilisateur non authentifié', HttpStatus.UNAUTHORIZED);
    }

    const rawOrgType: string | undefined =
      user?.organization?.organismeType ??
      user?.organismeType ??
      user?.user?.organization?.organismeType;

    const orgType = normalizeOrgType(rawOrgType);
    const allowedFields = orgType ? ORG_ALLOWED_FIELDS[orgType] : [];

    const filteredDto: any = {
      jour: dto.jour,
      mois: dto.mois,
      annee: dto.annee,
    };

    for (const key of allowedFields) {
      if ((dto as any)[key] !== undefined) {
        filteredDto[key] = (dto as any)[key];
      }
    }

    return this.journalChantierService.create(projectId, filteredDto, user);
  }

  // ✅ today get-or-create
  @UseGuards(JwtAuthGuard)
  @Get('project/:projectId/today')
  @ApiOperation({ summary: 'Get or create today journal for a project' })
  @ApiParam({ name: 'projectId', description: 'Project ID', type: 'number' })
  async getOrCreateToday(
    @Param('projectId', ParseIntPipe) projectId: number,
    @UserDecorator() user: any,
  ) {
    return this.journalChantierService.getOrCreateToday(projectId, user);
  }

  @UseGuards(JwtAuthGuard)
  @Patch(':id')
  async update(
    @Param('id') id: string,
    @Body() dto: UpdateJournalChantierDto,
    @UserDecorator() user: any,
  ) {
    return this.journalChantierService.update(id, dto, user);
  }

  @UseGuards(JwtAuthGuard)
  @Get('allowed-fields')
  async getAllowedFields(@UserDecorator() user: any) {
    const rawOrgType: string | undefined =
      user?.organization?.organismeType ??
      user?.organismeType ??
      user?.user?.organization?.organismeType;

    const orgType = normalizeOrgType(rawOrgType);

    return {
      orgType: orgType ?? null,
      allowedFields: orgType ? ORG_ALLOWED_FIELDS[orgType] : [],
    };
  }

  @UseGuards(JwtAuthGuard)
  @Get('project/:projectId')
  findAllByProject(@Param('projectId', ParseIntPipe) projectId: number) {
    return this.journalChantierService.findAllByProject(projectId);
  }
}