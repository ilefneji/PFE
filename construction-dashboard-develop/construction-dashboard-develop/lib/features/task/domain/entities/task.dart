class Task {
  final int? id;
  final String name;
  final String description;
  final List<int> taskControlIds;

  Task({
    this.id,
    required this.name,
    required this.description,
    required this.taskControlIds,
  });

  factory Task.fromJson(Map<String, dynamic> json) {
    return Task(
      id: json['id'],
      name: json['name'],
      description: json['description'],
      taskControlIds: json['taskControlIds'] != null
          ? List<int>.from(json['taskControlIds'])
          : [],
    );
  }

  Map<String, dynamic> toJson() {
    final data = {
      'name': name,
      'description': description,
      'taskControlIds': taskControlIds,
    };

   
    return data;
  }


  Task copyWith({
    int? id,
    String? name,
    String? description,
    List<int>? taskControlIds,
  }) {
    return Task(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      taskControlIds: taskControlIds ?? this.taskControlIds,
    );
  }
}
