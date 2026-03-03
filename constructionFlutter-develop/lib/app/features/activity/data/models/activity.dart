
class ActivityModelMapper {
  static List<ActivityModel>? transformToModel(final entity) {
    try {
      if (entity != null && entity is List) {
        return entity.map((e) => ActivityModel.fromJson(e)).toList();
      } else {
        return null; // or handle it accordingly based on your requirements
      }
    } catch (e) {
      rethrow;
    }
  }
}

class ActivityModel {
  ActivityModel(
      {this.id,
      this.name,
      this.description,
      this.delai,
      this.delaiUnity,
      this.documentation,
      this.zone,
      this.projectId,
      this.menuItems,
      this.defectActivities,
      this.eventItems,
      this.eventActivities,
      this.taskControlsIds,
      this.activityUsersIds,
      this.activityUsers,
      this.taskControls});

  final int? id;
  final String? name;
  final int? delai;
  final String? delaiUnity;
  final String? description;
  final String? documentation;
  final String? zone;
  final int? projectId;
  final List<int>? menuItems;
  final List<int>? defectActivities;
  final List<int>? eventItems;
  final List<int>? eventActivities;
  final List<int>? taskControlsIds;
  final List<int?>? activityUsersIds;
  final List<ActivityUser>? activityUsers;
  final List<TaskActivity>? taskControls;

  factory ActivityModel.fromJson(Map<String, dynamic> json) => ActivityModel(
        id: json['id'],
        name: json['name'],
        delai: json['delai'],
        taskControls: json['taskControls'] == null
            ? []
            : List<TaskActivity>.from(
                json['taskControls']!.map((x) => TaskActivity.fromJson(x))),
        delaiUnity: json['delai_unity'],
        description: json['description'],
        documentation: json['documentation'],
        zone: json['zone'],
        projectId: json['projectId'],
        activityUsers: json['activityUsers'] == null
            ? []
            : List<ActivityUser>.from(
                json['activityUsers']!.map((x) => ActivityUser.fromJson(x))),
      );

  Map<String, dynamic> toJson() => {
        'name': name,
        'description': description,
        'documentation': documentation,
        'delai': delai,
        'delai_unity': delaiUnity,
        'zone': zone,
        'projectId': projectId,
        'menuItems': menuItems?.map((x) => x).toList(),
        'defectActivities': defectActivities?.map((x) => x).toList(),
        'eventItems': eventItems?.map((x) => x).toList(),
        'eventActivities': eventActivities?.map((x) => x).toList(),
        'taskControlsIds': taskControlsIds?.map((x) => x).toList(),
        'activityUsers': activityUsersIds?.map((x) => x).toList(),
      };

  @override
  String toString() =>
      '$name, $description, $documentation, $zone, $projectId, $menuItems, $defectActivities, $eventItems, $eventActivities, $taskControlsIds, ';
}

class ActivityUser {
  ActivityUser({
    required this.id,
    required this.activityId,
    required this.userId,
    required this.user,
  });

  final int? id;
  final int? activityId;
  final int? userId;
  final UserImageActivity? user;

  factory ActivityUser.fromJson(Map<String, dynamic> json) => ActivityUser(
        id: json['id'],
        activityId: json['activityId'],
        userId: json['userId'],
        user: json['user'] == null
            ? null
            : UserImageActivity.fromJson(json['user']),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'activityId': activityId,
        'userId': userId,
        'user': user?.toJson(),
      };

  @override
  String toString() => '$id, $activityId, $userId, $user, ';
}

class UserImageActivity {
  UserImageActivity({
    required this.firstname,
    required this.lastname,
    required this.image,
  });

  final String? firstname;
  final String? lastname;
  final Image? image;

  factory UserImageActivity.fromJson(Map<String, dynamic> json) =>
      UserImageActivity(
        firstname: json['firstname'],
        lastname: json['lastname'],
        image: json['image'] == null ? null : Image.fromJson(json['image']),
      );

  Map<String, dynamic> toJson() => {
        'firstname': firstname,
        'lastname': lastname,
        'image': image?.toJson(),
      };

  @override
  String toString() => '$firstname, $lastname, $image, ';
}

class Image {
  Image({
    required this.path,
  });

  final String? path;

  factory Image.fromJson(Map<String, dynamic> json) => Image(
        path: json['path'],
      );

  Map<String, dynamic> toJson() => {
        'path': path,
      };

  @override
  String toString() => '$path, ';
}

class TaskActivity {
  TaskActivity({
    required this.id,
    required this.status,
    required this.activityId,
    required this.taskControlId,
    required this.evidencePath,
    required this.description,
    required this.taskControl,
  });

  final int? id;
  final String? status;
  final int? activityId;
  final int? taskControlId;
  final String? evidencePath;
  final String? description;
  final TaskControlActivity? taskControl;

  factory TaskActivity.fromJson(Map<String, dynamic> json)=> TaskActivity(
      id: json["id"],
      status: json["status"],
      activityId: json["activityId"],
      taskControlId: json["taskControlId"],
      evidencePath: json["evidencePath"],
      description: json["description"],
      taskControl: json["taskControl"] == null ? null : TaskControlActivity.fromJson(json["taskControl"]),
    );

}

class TaskControlActivity {
  TaskControlActivity({
    required this.id,
    required this.name,
    required this.description,
    required this.referencePath,
    required this.taskId,
    required this.task,
  });

  final int? id;
  final String? name;
  final String? description;
  final String? referencePath;
  final int? taskId;
  final Task? task;

  factory TaskControlActivity.fromJson(Map<String, dynamic> json){
    return TaskControlActivity(
      id: json["id"],
      name: json["name"],
      description: json["description"],
      referencePath: json["referencePath"],
      taskId: json["taskId"],
      task: json["task"] == null ? null : Task.fromJson(json["task"]),
    );
  }

}

class Task {
  Task({
    required this.id,
    required this.name,
    required this.description,
  });

  final int? id;
  final String? name;
  final String? description;

  factory Task.fromJson(Map<String, dynamic> json)=> Task(
      id: json["id"],
      name: json["name"],
      description: json["description"],
    );

}
extension TaskActivityListExtensions on List<TaskActivity> {
  /// Get all Task names from the nested TaskControlActivity.task
  List<String?> get allTaskNames => map((taskActivity) => taskActivity.taskControl?.task?.name)
        .where((name) => name != null).toSet()
        .toList();

  /// Get all TaskControlActivity objects (non-null)
  List<TaskControlActivity> get allTaskControlActivities => map((taskActivity) => taskActivity.taskControl)
        .where((taskControl) => taskControl != null)
        .cast<TaskControlActivity>()
        .toList();
}
