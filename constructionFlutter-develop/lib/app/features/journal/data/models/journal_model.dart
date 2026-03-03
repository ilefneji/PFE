import '../../../login/data/models/user.dart';

class JournalModelMapper {
  static List<JournalModel>? transformToModel(final entity) {
    try {
      if (entity != null && entity is List) {
        return entity
            .map((e) => JournalModel.fromJson(Map<String, dynamic>.from(e)))
            .toList();
      }
      return null;
    } catch (e) {
      rethrow;
    }
  }
}



class JournalModel {
  JournalModel({
    this.id,
    this.projectId,
    this.userId,
    this.organizationId,
    this.organismeType,
    this.status,

    this.jour,
    this.mois,
    this.annee,

    this.meteo,
    this.accidents,
    this.materiaux,
    this.essaisControle,
    this.experience,
    this.observations,

    this.ressources,
    this.approvisionnement,
    this.travaux,

    this.sentAt,
    this.reminderSentAt,
    this.createdAt,
    this.updatedAt,

    this.user,

    // computed by backend
    this.isEditable,
    this.lockedReason,
  });

  final String? id;

  // 🔽 read-only useful fields
  final int? projectId;
  final int? userId;
  final int? organizationId;
  final String? organismeType; // 'bureau_controle' / 'bureau_etude' / 'entreprise_execution'
  final String? status; // DRAFT / SUBMITTED / LOCKED / ARCHIVED (or whatever you use)

  final int? jour;
  final int? mois;
  final int? annee;

  final String? meteo;
  final String? accidents;
  final String? materiaux;
  final String? essaisControle;
  final String? experience;
  final String? observations;

  final String? ressources;
  final String? approvisionnement;
  final String? travaux;

  final DateTime? sentAt;
  final DateTime? reminderSentAt;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  final User? user;

  // computed
  final bool? isEditable;
  final String? lockedReason;

  factory JournalModel.fromJson(Map<String, dynamic> json) => JournalModel(
        id: json['id']?.toString(),
        projectId: json['projectId'],
        userId: json['userId'],
        organizationId: json['organizationId'],
        organismeType: json['organismeType'],
        status: json['status'],

        jour: json['jour'],
        mois: json['mois'],
        annee: json['annee'],

        meteo: json['meteo'],
        accidents: json['accidents'],
        materiaux: json['materiaux'],
        essaisControle: json['essaisControle'],
        experience: json['experience'],
        observations: json['observations'],

        ressources: json['ressources'],
        approvisionnement: json['approvisionnement'],
        travaux: json['travaux'],

        sentAt: json['sentAt'] != null ? DateTime.parse(json['sentAt']) : null,
        reminderSentAt: json['reminderSentAt'] != null
            ? DateTime.parse(json['reminderSentAt'])
            : null,

        createdAt: json['createdAt'] != null
            ? DateTime.parse(json['createdAt'])
            : null,
        updatedAt: json['updatedAt'] != null
            ? DateTime.parse(json['updatedAt'])
            : null,

        user: json['user'] == null
            ? null
            : User.fromJson(Map<String, dynamic>.from(json['user'])),

        isEditable: json['isEditable'],
        lockedReason: json['lockedReason'],
      );

  /// ✅ Only send editable fields. Do NOT send userId/projectId/orgId from Flutter.
  Map<String, dynamic> toUpdateJson() => {
        'meteo': meteo,
        'accidents': accidents,
        'materiaux': materiaux,
        'essaisControle': essaisControle,
        'experience': experience,
        'observations': observations,
        'ressources': ressources,
        'approvisionnement': approvisionnement,
        'travaux': travaux,
      }..removeWhere((k, v) => v == null);

        /// ✅ Create payload: date parts + editable fields only
  Map<String, dynamic> toCreateJson() => {
        'jour': jour,
        'mois': mois,
        'annee': annee,
        'meteo': meteo,
        'accidents': accidents,
        'materiaux': materiaux,
        'essaisControle': essaisControle,
        'experience': experience,
        'observations': observations,
        'ressources': ressources,
        'approvisionnement': approvisionnement,
        'travaux': travaux,
      }..removeWhere((k, v) => v == null);
}
