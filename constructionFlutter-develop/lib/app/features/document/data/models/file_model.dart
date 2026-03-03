class FileModelMapper {
  static List<FileModel>? transformToModel(final entity) {
    try {
      if (entity != null && entity is List) {
        return entity.map((e) => FileModel.fromJson(e)).toList();
      } else {
        return null; // or handle it accordingly based on your requirements
      }
    } catch (e) {
      rethrow;
    }
  }
}

class FileModel {
  FileModel({
     this.id,
     this.path,
     this.name,
     this.folderId,
     this.size,
     this.createdAt,
     this.updatedAt,
  });

  final int? id;
  final String? path;
  final String? name;
  final int? folderId;
  final String? size;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  factory FileModel.fromJson(Map<String, dynamic> json)=> FileModel(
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

  @override
  String toString()=> '$id, $path, $name, $folderId, $size, $createdAt, $updatedAt, ';
}