import 'dart:convert';

class ProjectModel {
  final int id;
  final String name;
  final String description;


  ProjectModel({
    required this.id,
    required this.name,
    required this.description,

  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'description': description,

    };
  }

  factory ProjectModel.fromMap(Map<String, dynamic> map) {
    return ProjectModel(
      id: map['id']?.toInt() ?? 0,
      name: map['name'] ?? '',
      description: map['description'] ?? '',

    );
  }

  String toJson() => json.encode(toMap());

  factory ProjectModel.fromJson(String source) => ProjectModel.fromMap(json.decode(source));

  ProjectModel copyWith({
    int? id,
    String? name,
    String? description,
    String? status,
    DateTime? startDate,
    DateTime? endDate,
    int? organizationId,
    int? createdById,
    DateTime? createdAt,
    DateTime? updatedAt,
    int? numberOfMembers,
  }) {
    return ProjectModel(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,

    );
  }
}
