import '../../../login/data/models/user.dart';

class EventRapportModelMapper {
  static List<EventRapportModel>? transformToModel(final entity) {
    try {
      if (entity != null && entity is List) {
        return entity.map((e) => EventRapportModel.fromJson(e)).toList();
      } else {
        return null; // or handle it accordingly based on your requirements
      }
    } catch (e) {
      print(e);
      rethrow;
    }
  }
}

class EventRapportModel {
  EventRapportModel({
    required this.nom,
    required this.comment,
    required this.zone,
    required this.eventId,
    required this.projectId,
    required this.parcourir,
    required this.userStatut,
    this.listObjections,
    this.id,
    this.pvUsers,
  });

  final int? id;
  final String? nom;
  final String? comment;
  final String? zone;
  final int? eventId;
  final int? projectId;
  final List<ObjectionEventModel>? listObjections;
  final List<Map<String, dynamic>>
      parcourir; // Changed to List<Map<String, dynamic>>
  final List<Map<String, dynamic>>
      userStatut; // Changed to List<Map<String, dynamic>>
  final List<PvUser>? pvUsers;

  factory EventRapportModel.fromJson(Map<String, dynamic> json) => EventRapportModel(
    comment: json['comment'],
        id: json['id'],
        nom: json['nom'],
        zone: json['zone'],
        eventId: json['eventId'],
        projectId: json['projectId'],
        listObjections: json['objections'] == null
            ? []
            : List<ObjectionEventModel>.from(json['objections']!
                .map((x) => ObjectionEventModel.fromJson(x))),
        parcourir: json['parcourir'] == null
            ? []
            : List<Map<String, dynamic>>.from(json['parcourir']),
        userStatut: json['userStatut'] == null
            ? []
            : List<Map<String, dynamic>>.from(json['userStatut']),
        pvUsers: json['pvUsers'] == null
            ? []
            : List<PvUser>.from(
                json['pvUsers']!.map((x) => PvUser.fromJson(x))),
      );

  Map<String, dynamic> toJson() => {
        'nom': nom,
        'comment': comment,
        'zone': zone,
        'eventId': eventId,
        'projectId': projectId,
        'parcourir': parcourir,
        // Directly returning the List<Map<String, dynamic>>
        'userStatut': userStatut,
        // Directly returning the List<Map<String, dynamic>>
      };

  @override
  String toString() => '$nom, $zone, $eventId, $parcourir';
}

class PvUser {
  PvUser({
    required this.id,
    required this.userId,
    required this.pvId,
    required this.approved,
    required this.statut,
    required this.createdAt,
    required this.updatedAt,
    required this.user,
  });

  final int? id;
  final int? userId;
  final int? pvId;
  final bool? approved;
  final String? statut;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final User? user;

  factory PvUser.fromJson(Map<String, dynamic> json) => PvUser(
        id: json['id'],
        userId: json['userId'],
        pvId: json['pvId'],
        approved: json['approved'],
        statut: json['statut'],
        createdAt: DateTime.tryParse(json['createdAt'] ?? ''),
        updatedAt: DateTime.tryParse(json['updatedAt'] ?? ''),
        user: json['user'] == null ? null : User.fromJson(json['user']),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'userId': userId,
        'pvId': pvId,
        'approved': approved,
        'statut': statut,
        'createdAt': createdAt?.toIso8601String(),
        'updatedAt': updatedAt?.toIso8601String(),
        'user': user?.toJson(),
      };

  @override
  String toString() =>
      '$id, $userId, $pvId, $approved, $statut, $createdAt, $updatedAt, $user, ';
}

class ObjectionEventModel {
  ObjectionEventModel({
    required this.id,
    required this.objection,
    required this.userId,
    required this.pvId,
    required this.createdAt,
    required this.updatedAt,
    required this.user,
  });

  final int? id;
  final String? objection;
  final int? userId;
  final int? pvId;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final User? user;

  factory ObjectionEventModel.fromJson(Map<String, dynamic> json) =>
      ObjectionEventModel(
        id: json['id'],
        objection: json['objection'],
        userId: json['userId'],
        pvId: json['pvId'],
        createdAt: DateTime.tryParse(json['createdAt'] ?? ''),
        updatedAt: DateTime.tryParse(json['updatedAt'] ?? ''),
        user: json['user'] == null ? null : User.fromJson(json['user']),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'objection': objection,
        'userId': userId,
        'pvId': pvId,
        'createdAt': createdAt?.toIso8601String(),
        'updatedAt': updatedAt?.toIso8601String(),
        'user': user?.toJson(),
      };
}

class User {
  User({
    required this.id,
    required this.firstname,
    required this.lastname,
    required this.image,
  });

  final int? id;
  final String? firstname;
  final String? lastname;
  final String? image;

  factory User.fromJson(Map<String, dynamic> json) => User(
        id: json['id'],
        firstname: json['firstname'],
        lastname: json['lastname'],
        image: json['image'] != null ? json['image']['path'] : null,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'firstname': firstname,
        'lastname': lastname,
        'image': image,
      };
}
