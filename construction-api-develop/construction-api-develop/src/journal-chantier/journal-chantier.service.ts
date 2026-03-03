import {
  Injectable,
  NotFoundException,
  BadRequestException,
  HttpException,
  HttpStatus,
} from '@nestjs/common';
//journal-chantier.service.ts
import { PrismaService } from '../prisma/prisma.service';
import { CreateJournalChantierDto } from './dto/create-journal-chantier.dto';
import { UpdateJournalChantierDto } from './dto/update-journal-chantier.dto';
import { FilterJournalDto } from './dto/filter-journal.dto';
import axios from 'axios';
const EDITABLE_FIELDS = [
  'meteo',
  'accidents',
  'materiaux',
  'ressources',
  'approvisionnement',
  'travaux',
  'essaisControle',
  'experience',
  'observations',
] as const;

type EditableField = (typeof EDITABLE_FIELDS)[number];

export function normalizeOrgType(input?: string): OrganismeType | null {
  if (!input) return null;
  const v = input.trim();

  // DB values
  if (v === 'bureau_controle') return 'bureau_controle';
  if (v === 'bureau_etude') return 'bureau_etude';
  if (v === 'entreprise_execution') return 'entreprise_execution';

  // old uppercase values (if still present in token/user)
  if (v === 'BUREAU_CONTROLE') return 'bureau_controle';
  if (v === 'BUREAU_ETUDE') return 'bureau_etude';
  if (v === 'ENTREPRISE_EXECUTION') return 'entreprise_execution';

  return null;
}
async function getWeatherSummary(latitude?: number, longitude?: number): Promise<string> {
  if (!latitude || !longitude) return 'Météo non disponible';
  try {
    const url = `https://api.open-meteo.com/v1/forecast?latitude=${latitude}&longitude=${longitude}&current_weather=true&timezone=Africa/Tunis`;
    const { data } = await axios.get(url);
    if (data && data.current_weather) {
      const { temperature, weathercode, windspeed } = data.current_weather;
      return `Température: ${temperature}°C, Vent: ${windspeed} km/h, Code météo: ${weathercode}`;
    }
    return 'Météo non disponible';
  } catch (e) {
    return 'Météo non disponible';
  }
}

export type OrganismeType =
  | 'bureau_controle'
  | 'bureau_etude'
  | 'entreprise_execution';

export const ORG_ALLOWED_FIELDS: Record<OrganismeType, string[]> = {
  bureau_controle: [
    'essaisControle',
    'accidents',
     ], 
  bureau_etude: ['observations'], 
  entreprise_execution: ['materiaux', 'experience', 'ressources', 'travaux', 'approvisionnement'],
};

function pickAllowed(dto: any, allowed: string[]) {
  const allowedSet = new Set(allowed);
  const out: Partial<Record<EditableField, any>> = {};

  for (const k of EDITABLE_FIELDS) {
    if (!allowedSet.has(k)) continue;
    if (dto?.[k] !== undefined) out[k] = dto[k];
  }

  return out;
}

const TZ = 'Africa/Tunis';

function getNowTunis(): Date {
  return new Date(new Date().toLocaleString('en-US', { timeZone: TZ }));
}

function canEditNowTunis(): boolean {
  const d = getNowTunis();

  // cutoff = next midnight (start of next day)
  const cutoff = new Date(d.getFullYear(), d.getMonth(), d.getDate() + 3, 0, 0, 0, 0);

  return d.getTime() < cutoff.getTime();
}

function diffChanges(before: any, after: any, keys: string[]) {
  const changes: any = {};
  for (const k of keys) {
    if (before?.[k] !== after?.[k]) {
      changes[k] = { before: before?.[k] ?? null, after: after?.[k] ?? null };
    }
  }
  return changes;
}

@Injectable()
export class JournalChantierService {
  constructor(private readonly prisma: PrismaService) { }

  // ✅ MUST be inside the class
  async getOrCreateToday(projectId: number, user: any) {
    console.log('[getOrCreateToday] projectId:', projectId, '| userId:', user?.id ?? user?.userId ?? user?.user?.id);

    const userId = user?.id ?? user?.userId ?? user?.user?.id;
    if (!userId) {
      throw new HttpException('Utilisateur non authentifié.', HttpStatus.UNAUTHORIZED);
    }

    const organizationId =
      user?.organizationId ??
      user?.organization?.id ??
      user?.user?.organizationId;

    if (!organizationId) {
      throw new HttpException('organizationId manquant pour cet utilisateur.', HttpStatus.BAD_REQUEST);
    }

    const rawOrgType: string | undefined =
      user?.organization?.organismeType ??
      user?.organismeType ??
      user?.user?.organization?.organismeType;

    const organismeType = normalizeOrgType(rawOrgType);

    const now = getNowTunis();
    const jour = now.getDate();
    const mois = now.getMonth() + 1;
    const annee = now.getFullYear();

    let journal = await this.prisma.prismaClient.journalChantier.findFirst({
      where: { projectId, jour, mois, annee },
      include: {
        user: { select: { id: true, firstname: true, lastname: true } },
        project: { select: { id: true, name: true } },
      },
    });

    if (!journal) {
      console.log('[getOrCreateToday] Aucun journal trouvé, création automatique...');

      journal = await this.prisma.prismaClient.journalChantier.create({
        data: {
          projectId,
          userId,
          organizationId,
          jour,
          mois,
          annee,
          status: 'DRAFT',
          meteo: 'N/A',
          accidents: null,
          materiaux: null,
          essaisControle: null,
          experience: null,
          observations: null,
          approvisionnement: null,
          ressources: null,
          travaux: null,
        },
        include: {
          user: { select: { id: true, firstname: true, lastname: true } },
          project: { select: { id: true, name: true } },
        },
      });
    }

    if (!journal.reminderSentAt) {
      await this.prisma.prismaClient.journalChantier.update({
        where: { id: journal.id },
        data: { reminderSentAt: new Date() },
      });
      journal.reminderSentAt = new Date();
    }

    const isEditable = !journal.sentAt && canEditNowTunis();

    return {
      ...journal,
      isEditable,
      lockedReason: isEditable
        ? null
        : journal.sentAt
          ? 'Journal déjà envoyé'
          : 'Lecture seule après 18h',
    };
  }

  async update(id: string, dto: UpdateJournalChantierDto, user: any) {
    const existingJournal = await this.prisma.prismaClient.journalChantier.findUnique({
      where: { id },
    });

    if (!existingJournal) {
      throw new NotFoundException(`Journal entry with ID ${id} not found`);
    }

    const actorId = user?.id ?? user?.userId ?? user?.user?.id;
    if (!actorId) {
      throw new HttpException('Utilisateur non authentifié.', HttpStatus.UNAUTHORIZED);
    }

    if (existingJournal.sentAt) {
      throw new HttpException('Journal déjà envoyé (lecture seule).', HttpStatus.FORBIDDEN);
    }

    if (!canEditNowTunis()) {
      throw new HttpException('Lecture seule après 18h.', HttpStatus.FORBIDDEN);
    }

    // ✅ HARD BLOCK: never accept these keys from client
    const forbiddenKeys = [
      'organismeType',
      'organizationId',
      'userId',
      'projectId',
      'jour',
      'mois',
      'annee',
      'sentAt',
      'status',
      'createdAt',
      'updatedAt',
      'reminderSentAt',
    ];
    for (const k of forbiddenKeys) {
      if ((dto as any)?.[k] !== undefined) delete (dto as any)[k];
    }

    // ✅ IMPORTANT: get actor orgType from DB (not from token)
    const actor = await this.prisma.prismaClient.user.findUnique({
      where: { id: actorId },
      include: { organization: true },
    });

    const org = normalizeOrgType(actor?.organization?.organismeType);
    const allowed = org ? ORG_ALLOWED_FIELDS[org] : [];

    const filtered = pickAllowed(dto, allowed);

    if (Object.keys(filtered).length === 0) {
      throw new HttpException(
        'Vous n’avez pas le droit de modifier ces champs.',
        HttpStatus.FORBIDDEN,
      );
    }

    return this.prisma.prismaClient.journalChantier.update({
      where: { id },
      data: filtered, // ✅ only editable fields, never organismeType
    });
  }



  async create(projectId: number, dto: CreateJournalChantierDto, user: any) {
    const userId = user?.id ?? user?.userId ?? user?.user?.id;
    if (!userId) {
      throw new BadRequestException('Auth user not found (missing user id)');
    }

    const organizationId =
      user?.organizationId ??
      user?.organization?.id ??
      user?.user?.organizationId;

    if (!organizationId) {
      throw new BadRequestException('organizationId manquant pour cet utilisateur');
    }

    const rawOrgType: string | undefined =
      user?.organization?.organismeType ??
      user?.organismeType ??
      user?.user?.organization?.organismeType;

    const organismeType = normalizeOrgType(rawOrgType);

    const existing = await this.prisma.prismaClient.journalChantier.findFirst({
      where: {
        projectId,
        organizationId,
        jour: dto.jour,
        mois: dto.mois,
        annee: dto.annee,
      },
    });

    // Optional duplicate protection
    // if (existing) {
    //   throw new BadRequestException('Journal déjà existant pour ce jour et cette organisation');
    // }

    const meteo = await getWeatherSummary(dto.latitude, dto.longitude);

    return this.prisma.prismaClient.journalChantier.create({
      data: {
        projectId,
        userId,
        organizationId,
        organismeType: organismeType ?? rawOrgType ?? null,

        jour: dto.jour,
        mois: dto.mois,
        annee: dto.annee,
        status: 'DRAFT',

        meteo,
        accidents: dto.accidents ?? null,
        materiaux: dto.materiaux ?? null,
        essaisControle: dto.essaisControle ?? null,
        experience: dto.experience ?? null,
        observations: dto.observations ?? null,
        approvisionnement: (dto as any).approvisionnement ?? null,
        ressources: (dto as any).ressources ?? null,
        travaux: (dto as any).travaux ?? null,
      },
      include: {
        user: { select: { id: true, firstname: true, lastname: true } },
        project: { select: { id: true, name: true } },
      },
    });
  }



  async findAllByProject(projectId: number) {
    const journals = await this.prisma.prismaClient.journalChantier.findMany({
      where: { projectId },
      orderBy: [
        { annee: 'desc' },
        { mois: 'desc' },
        { jour: 'desc' },
      ],
    });
    console.log('[findAllByProject] projectId:', projectId, '| count:', journals.length);
    return journals;
  }
}