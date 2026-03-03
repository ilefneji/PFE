class ZoneModelMapper {
  static List<ZoneModel>? transformToModel(final entity) {
    try {
      if (entity != null && entity is List) {
        return entity.map((e) => ZoneModel.fromJson(e)).toList();
      } else {
        return null; // or handle it accordingly based on your requirements
      }
    } catch (e) {
      rethrow;
    }
  }
}

class ZoneModel {
  ZoneModel({
    this.id,
    this.name,
    this.description,
    this.fileId,
    this.projectId,
    this.fileZone,
  });

  final int? id;

  final String? name;
  final String? description;
  final int? fileId;
  final ZoneFile? fileZone;
  final int? projectId;

  factory ZoneModel.fromJson(Map<String, dynamic> json) => ZoneModel(
        id: json['id'],
        name: json['name'],
        description: json['description'],
        fileId: json['fileId'],
        projectId: json['projectId'],
        fileZone: json['file'] != null
            ? ZoneFile.fromJson(json['file'])
            : null,
      );

  Map<String, dynamic> toJson() => {
        'name': name,
        'description': description,
        'fileId': fileId,
        'projectId': projectId,
      };
}

class ZoneFile {
  ZoneFile({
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

  factory ZoneFile.fromJson(Map<String, dynamic> json) => ZoneFile(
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
