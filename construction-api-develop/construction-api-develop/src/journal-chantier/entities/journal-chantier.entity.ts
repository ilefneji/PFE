import { ApiProperty } from '@nestjs/swagger';
//journal.chantier.entity.ts
export class JournalChantier {
  @ApiProperty({ description: 'Unique identifier' })
  id: string;

  @ApiProperty({ description: 'Date du journal' })
  date: Date;

  @ApiProperty({ description: 'Project ID' })
  projectId: number;

  @ApiProperty({ description: 'Organization ID' })
  organizationId: number;

  @ApiProperty({ description: 'Type d\'organisme' })
  organismeType: string;

  @ApiProperty({ description: 'Status du journal' })
  status: 'DRAFT' | 'SUBMITTED' | 'LOCKED' | 'ARCHIVED';

  @ApiProperty({ description: 'Données dynamiques selon AllowedFieldsByOrganismeType', type: 'object' })
  fieldsData: Record<string, any>;

  @ApiProperty({ description: 'Latitude', required: false })
  latitude?: number;

  @ApiProperty({ description: 'Longitude', required: false })
  longitude?: number;

  @ApiProperty({ description: 'Créé par (userId)' })
  createdBy: number;

  @ApiProperty({ description: 'Date de création' })
  createdAt: Date;

  @ApiProperty({ description: 'Date de mise à jour' })
  updatedAt: Date;

  @ApiProperty({ description: 'Raison du verrouillage', required: false })
  lockedReason?: string;

  @ApiProperty({ description: 'Historique des actions', type: 'array', required: false })
  history?: any[];
}
