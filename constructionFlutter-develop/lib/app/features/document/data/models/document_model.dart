import 'file_model.dart';
import 'folder_model.dart';

class DocumentModelMapper {
  static List<DocumentModel>? transformToModel(final entity) {
    try {
      if (entity != null && entity is List) {
        return entity.map((e) => DocumentModel.fromJson(e)).toList();
      } else {
        return null; // or handle it accordingly based on your requirements
      }
    } catch (e) {
      rethrow;
    }
  }
}

class DocumentModel {
  DocumentModel({required this.id, required this.name, required this.fileCount, required this.subfolderCount, required this.files, required this.subfolders, required this.updatedAt, required this.createdAt});

  final int? id;
  final String? name;
  final int? fileCount;
  final int? subfolderCount;
  final List<FileModel> files;
  final List<FolderModel> subfolders;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  factory DocumentModel.fromJson(Map<String, dynamic> json) => DocumentModel(
        id: json['id'],
        name: json['name'],
        fileCount: json['fileCount'],
        subfolderCount: json['subfolderCount'],
        files: json['files'] == null ? [] : List<FileModel>.from(json['files']!.map((x) => FileModel.fromJson(x))),
        subfolders: json['subfolders'] == null ? [] : List<FolderModel>.from(json['subfolders']!.map((x) => FolderModel.fromJson(x))),
        createdAt: DateTime.tryParse(json['createdAt'] ?? ''),
        updatedAt: DateTime.tryParse(json['updatedAt'] ?? ''),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'fileCount': fileCount,
        'subfolderCount': subfolderCount,
        'files': files.map((x) => x).toList(),
        'subfolders': subfolders.map((x) => x?.toJson()).toList(),
      };

  @override
  String toString() => '$id, $name, $fileCount, $subfolderCount, $files, $subfolders, ';
}

class Count {
  Count({
    required this.files,
    required this.children,
  });

  final int? files;
  final int? children;

  factory Count.fromJson(Map<String, dynamic> json) => Count(
        files: json['files'],
        children: json['children'],
      );

  Map<String, dynamic> toJson() => {
        'files': files,
        'children': children,
      };

  @override
  String toString() => '$files, $children, ';
}
