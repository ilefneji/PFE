import '../../../login/data/models/user.dart';

class PvModelMapper {
  static List<PvModel>? transformToModel(final entity) {
    try {
      if (entity != null && entity is List) {
        return entity.map((e) => PvModel.fromJson(e)).toList();
      } else {
        return null; // or handle it accordingly based on your requirements
      }
    } catch (e) {
      print(e);
      rethrow;
    }
  }
}

class PvModel {
  PvModel({
    this.id,
    this.userId,
    this.eventId,
    this.projectId,
    this.zone,
    this.nom,
    this.comments,
    this.file,
    required this.userStatut,
  });

  final int? id;
  final int? userId;
  final int? eventId;
  final int? projectId;
  final String? zone;
  final String? nom;
  final CommentFileModel? file;
  final List<CommentModel>? comments;
  final List<Map<String, dynamic>>
      userStatut; // Changed to List<Map<String, dynamic>>
  factory PvModel.fromJson(Map<String, dynamic> json) => PvModel(
        id: json['id'],
        userId: json['userId'],
        projectId: json['projectId'],
        userStatut: json['userStatut'] == null
            ? []
            : List<Map<String, dynamic>>.from(json['userStatut']),
        eventId: json['eventId'],
        zone: json['zone'],
        nom: json['nom'],
        comments: json['comments'] == null
            ? []
            : List<CommentModel>.from(
                json['comments']!.map((x) => CommentModel.fromJson(x))),
        file: json['file'] == null
            ? null
            : CommentFileModel.fromJson(json['file']),
      );

  Map<String, dynamic> toJson() => {
        'userId': userId,
        'eventId': eventId,
        'projectId': projectId,
        'zone': zone,
        'nom': nom,
        'userStatut': userStatut,
        'comments': comments?.map((x) => x?.toJson()).toList(),
      };
}

class CommentModel {
  CommentModel({
    this.id,
    this.content,
    this.dateCreated,
    this.userId,
    this.pvCommentId,
    this.fileId,
    this.file,
    this.user,
  });

  final int? id;
  final String? content;
  final DateTime? dateCreated;
  final int? userId;
  final int? pvCommentId;
  final int? fileId;
  final User? user;
  final CommentFileModel? file;

  factory CommentModel.fromJson(Map<String, dynamic> json) => CommentModel(
        id: json['id'],
        content: json['content'],
        dateCreated: DateTime.tryParse(json['dateCreated'] ?? ''),
        userId: json['userId'],
        pvCommentId: json['pvCommentId'],
        file: json['file'] == null
            ? null
            : CommentFileModel.fromJson(json['file']),
        user: json['user'] == null ? null : User.fromJson(json['user']),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'content': content,
        'dateCreated': dateCreated?.toIso8601String(),
        'userId': userId,
        'fileId': fileId,
        'pvCommentId': pvCommentId,
        'user': user?.toJson(),
      };
}

class CommentFileModel {
  CommentFileModel({
    required this.id,
    required this.path,
    required this.name,
    required this.folderId,
    required this.size,
    required this.createdAt,
    required this.updatedAt,
  });

  final int? id;
  final String? path;
  final String? name;
  final dynamic folderId;
  final dynamic size;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  factory CommentFileModel.fromJson(Map<String, dynamic> json) =>
      CommentFileModel(
        id: json['id'],
        path: json['path'],
        name: json['name'],
        folderId: json['folderId'],
        size: json['size'],
        createdAt: DateTime.tryParse(json['createdAt'] ?? ''),
        updatedAt: DateTime.tryParse(json['updatedAt'] ?? ''),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'path': path,
        'name': name,
        'folderId': folderId,
        'size': size,
        'createdAt': createdAt?.toIso8601String(),
        'updatedAt': updatedAt?.toIso8601String(),
      };
}
