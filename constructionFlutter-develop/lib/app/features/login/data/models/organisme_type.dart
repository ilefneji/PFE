enum OrganismeType {
  bureauEtude,
  bureauControle,
  entrepriseExecution,
}

extension OrganismeTypeExtension on OrganismeType {
  String get label {
    switch (this) {
      case OrganismeType.bureauEtude:
        return "Bureau d'étude";
      case OrganismeType.bureauControle:
        return "Bureau de contrôle";
      case OrganismeType.entrepriseExecution:
        return "Entreprise d'exécution";
    }
  }

  String get apiValue {
    switch (this) {
      case OrganismeType.bureauEtude:
        return "BUREAU_ETUDE";
      case OrganismeType.bureauControle:
        return "BUREAU_CONTROLE";
      case OrganismeType.entrepriseExecution:
        return "ENTREPRISE_EXECUTION";
    }
  }
}
