class TaskReserveModel {
  TaskReserveModel({
    required this.id,
    required this.name,
    required this.description,
    required this.taskControls,
  });

  final int? id;
  final String? name;
  final String? description;
  final List<TaskControl> taskControls;

  factory TaskReserveModel.fromJson(Map<String, dynamic> json)=> TaskReserveModel(
      id: json['id'],
      name: json['name'],
      description: json['description'],
      taskControls: json['taskControls'] == null ? [] : List<TaskControl>.from(json['taskControls']!.map((x) => TaskControl.fromJson(x))),
    );

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'description': description,
    'taskControls': taskControls.map((x) => x?.toJson()).toList(),
  };

}

class TaskControl {
  TaskControl({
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

  factory TaskControl.fromJson(Map<String, dynamic> json)=> TaskControl(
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
