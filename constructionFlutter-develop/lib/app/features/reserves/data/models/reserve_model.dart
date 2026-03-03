import '../../../document/data/models/file_model.dart';
import '../../domain/models/marker_model.dart';

class ReserveModelMapper {
  static List<ReserveModel>? transformToModel(final entity) {
    try {
      if (entity != null && entity is List) {
        return entity.map((e) => ReserveModel.fromJson(e)).toList();
      } else {
        return null; // or handle it accordingly based on your requirements
      }
    } catch (e) {
      print(e);
    }
  }
}

class ReserveModel {
  ReserveModel({
    this.nom,
    this.idFilePlan,
    this.userId,
    this.projectId,
    this.declaration,
    this.priority,
    this.imagesId,
    this.imagesPath,
    this.markers,
    this.filePlan,
    this.localisation,
  });

  final String? nom;
  final int? idFilePlan;
  final int? projectId;
  final int? userId;
  final String? declaration;
  final String? priority;
  final List<int>? imagesId;
  final List<String>? imagesPath;
  final List<MarkerModel>? markers;
  final FilePlan? filePlan;
  final String? localisation;

  factory ReserveModel.fromJson(Map<String, dynamic> json) => ReserveModel(
        nom: json['nom'],
        projectId: json['projectId'],
        declaration: json['declaration'],
        priority: json['priority'],
        localisation: json['localisation'],
        imagesPath: json['images'] == null
            ? []
            : List<String>.from(json['images']!.map((x) => x)),
        markers: json['markers'] == null
            ? []
            : List<MarkerModel>.from(
                json['markers']!.map((x) => MarkerModel.fromJson(x))),
        filePlan: json['filePlan'] == null
            ? null
            : FilePlan.fromJson(json['filePlan']),
      );

  Map<String, dynamic> toJson() => {
        'nom': nom,
        'projectId': projectId,
        'idFilePlan': idFilePlan,
        'userId': userId,
        'declaration': declaration,
        'priority': priority,
        'localisation': localisation,
        'images': imagesId?.map((x) => x).toList(),
        'markers': markers?.map((x) => x?.toJson()).toList(),
      };

  @override
  String toString() => '$nom, $projectId, $declaration, $priority, $imagesPath, $markers, ';
}

class FilePlan {
  FilePlan({
    required this.id,
    required this.path,
    required this.name,
  });

  final int? id;
  final String? path;
  final String? name;

  factory FilePlan.fromJson(Map<String, dynamic> json) {
    return FilePlan(
      id: json["id"],
      path: json["path"],
      name: json["name"],
    );
  }
}
