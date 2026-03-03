import 'document_model.dart';
import 'file_model.dart';

class FolderModelMapper {
  static List<FolderModel>? transformToModel(final entity) {
    try {
      if (entity != null && entity is List) {
        return entity.map((e) => FolderModel.fromJson(e)).toList();
      } else {
        return null; // or handle it accordingly based on your requirements
      }
    } catch (e) {
      rethrow;
    }
  }
}

class FolderModel {
  FolderModel({
     this.id,
     this.name,
     this.parentId,
     this.projectId,
     this.createdAt,
     this.updatedAt,
     this.files,
     this.count,
     this.subfolders,
  });

  final int? id;
  final String? name;
  final int? parentId;
  final int? projectId;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final List<FileModel>? files;
  final Count? count;
  final List<FolderModel>? subfolders;

  factory FolderModel.fromJson(Map<String, dynamic> json)=> FolderModel(
      id: json['id'],
      name: json['name'],
      parentId: json['parentId'],
      projectId: json['projectId'],
      createdAt: DateTime.tryParse(json['createdAt'] ?? ''),
      updatedAt: DateTime.tryParse(json['updatedAt'] ?? ''),
      files: json['files'] == null ? [] : List<FileModel>.from(json['files']!.map((x) => FileModel.fromJson(x))),
      count: json['_count'] == null ? null : Count.fromJson(json['_count']),
      subfolders: json['subfolders'] == null ? [] : List<FolderModel>.from(json['subfolders']!.map((x) => FolderModel.fromJson(x))),
    );

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'parentId': parentId,
    'projectId': projectId,
    'createdAt': createdAt?.toIso8601String(),
    'updatedAt': updatedAt?.toIso8601String(),
    'files': files?.map((x) => x?.toJson()).toList(),
    '_count': count?.toJson(),
    'subfolders': subfolders?.map((x) => x?.toJson()).toList(),
  };

  @override
  String toString()=> '$id, $name, $parentId, $projectId, $createdAt, $updatedAt, $files, $count, $subfolders, ';

}
extension FolderModelExtension on FolderModel {
  static FolderModel empty() => FolderModel(
      id: -1,
      name: 'No Data',
      files: [],
      subfolders: [],
    );
}

