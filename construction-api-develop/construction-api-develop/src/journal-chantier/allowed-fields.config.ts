//allowed-fields.config.tn
export const AllowedFieldsByOrganismeType = {
  BUREAU_CONTROLE: [
    'essaisControle',
    'nonConformites',
    'observations',
  ],
  BUREAU_ETUDE: [
    'visa',
    'plans',
    'instructionsTechniques',
  ],
  ENTREPRISE_EXECUTION: [
    'avancement',
    'ressources',
    'materiel',
    'incidents',
  ],
} as const;

export type OrganismeType = keyof typeof AllowedFieldsByOrganismeType;
