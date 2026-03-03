class TaskModelMapper {
  static List<TaskModel>? transformToModel(final entity) {
    try {
      if (entity != null && entity is List) {
        return (entity).map((e) => TaskModel.fromJson(e)).toList();
      } else {
        return null; // or handle it accordingly based on your requirements
      }
    } catch (e) {
      rethrow;
    }
  }
}
class TaskModel {
  TaskModel({
    required this.id,
    required this.name,
    required this.description,
    required this.taskControls,
  });

  final int? id;
  final String? name;
  final String? description;
  final List<TaskControl> taskControls;

  factory TaskModel.fromJson(Map<String, dynamic> json)=> TaskModel(
      id: json['id'],
      name: json['name'],
      description: json['description'],
      taskControls: json['taskControls'] == null ? [] : List<TaskControl>.from(json['taskControls']!.map((x) => TaskControl.fromJson(x))),
    );

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'description': description,
    'taskControls': taskControls.map((x) => x.toJson()).toList(),
  };

  @override
  String toString()=> '$id, $name, $description, $taskControls, ';
}

class TaskControl {
  TaskControl({
    required this.id,
    required this.name,
    required this.description,
    required this.referencePath,
    required this.status,
    required this.taskId,
  });

  final int? id;
  final String? name;
  final String? description;
  final String? referencePath;
  final String? status;
  final int? taskId;

  factory TaskControl.fromJson(Map<String, dynamic> json)=> TaskControl(
      id: json['id'],
      name: json['name'],
      description: json['description'],
      referencePath: json['referencePath'],
      status: json['status'],
      taskId: json['taskId'],
    );

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'description': description,
    'referencePath': referencePath,
    'status': status,
    'taskId': taskId,
  };

  @override
  String toString()=> '$id, $name, $description, $referencePath, $status, $taskId, ';
}
class TaskActivityControl {
  TaskActivityControl({
     this.id,
     this.name,
     this.description,
     this.referencePath,
     this.taskId,
  });

  final int? id;
  final String? name;
  final String? description;
  final String? referencePath;
  final int? taskId;

  factory TaskActivityControl.fromJson(Map<String, dynamic> json)=> TaskActivityControl(
      id: json['id'],
      name: json['name'],
      description: json['description'],
      referencePath: json['referencePath'],
      taskId: json['taskId'],
    );

}
