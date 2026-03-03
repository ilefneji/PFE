class ReserveModelMapper {
  static List<ControlTaskModel>? transformToModel(final entity) {
    try {
      if (entity != null && entity is List) {
        return entity.map((e) => ControlTaskModel.fromJson(e)).toList();
      } else {
        return null; // or handle it accordingly based on your requirements
      }
    } catch (e) {
      print(e);
      rethrow;
    }
  }
}
class ControlTaskModel {
  ControlTaskModel({
    required this.id,
    required this.name,
    required this.description,
    required this.referencePath,
    required this.taskId,
  });

  final int? id;
  final String? name;
  final String? description;
  final String? referencePath;
  final int? taskId;

  factory ControlTaskModel.fromJson(Map<String, dynamic> json)=> ControlTaskModel(
      id: json['id'],
      name: json['name'],
      description: json['description'],
      referencePath: json['referencePath'],
      taskId: json['taskId'],
    );

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'description': description,
    'referencePath': referencePath,
    'taskId': taskId,
  };

}
