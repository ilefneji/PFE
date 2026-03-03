import '../../../../core/helpers/helpers.dart';
import '../../../home/data/models/project.dart';
import '../../../login/data/models/user.dart';

class EventModelMapper {
  static List<EventModel>? transformToModel(final entity) {
    try {
      if (entity != null && entity is List) {
        return entity.map((e) => EventModel.fromJson(e)).toList();
      } else {
        return null; // or handle it accordingly based on your requirements
      }
    } catch (e) {
      print(e);
      rethrow;
    }
  }
}

class EventModel {
  EventModel({
    this.eventData,
    this.eventActivityData,
    this.id,
    this.userId,
    this.title,
    this.description,
    this.zone,
    this.name,
    this.duration,
    this.date,
    this.startHour,
    this.endHour,
    this.project,
    this.projectId,
    this.eventUsers,
    this.eventSections,
    this.activities,
  });

  final int? id;
  final int? userId;
  final String? title;
  final String? description;
  final String? zone;
  final String? name;
  final String? duration;
  final String? date;
  final String? startHour;
  final String? endHour;
  final int? projectId;
  final ProjectModel? project;
  List<EventData>? eventData;
  List<EventActivityData>? eventActivityData;
  final List<EventUser>? eventUsers;
  final List<dynamic>? eventSections;
  final List<ActivityElement>? activities;

  factory EventModel.fromJson(Map<String, dynamic> json) => EventModel(
        id: json['id'],
        userId: json['userId'],
        title: json['title'],
        description: json['description'],
        zone: json['zone'],
        name: json['name'],
        date: json['date'],
        duration: Helper.calculateDuration(json['startHour'], json['endHour']),
        startHour: json['startHour'],
        endHour: json['endHour'],
        project: json['project'] != null ? ProjectModel.fromJson(json['project']) : null,
        projectId: json['projectId'],
        eventUsers: json['eventUsers'] == null ? [] : List<EventUser>.from(json['eventUsers']!.map((x) => EventUser.fromJson(x))),
        eventSections: json['eventSections'] == null ? [] : List<dynamic>.from(json['eventSections']!.map((x) => x)),
        activities: json['activities'] == null ? [] : List<ActivityElement>.from(json['activities']!.map((x) => ActivityElement.fromJson(x))),
      );

  Map<String, dynamic> toJson() => {
        'userId': userId,
        'title': title,
        'description': description,
        'zone': zone,
        'name': name,
        'date': date,
        'startHour': startHour,
        'endHour': endHour,
        'projectId': projectId,
        'eventUsers': eventData?.map((x) => x?.toJson()).toList() ?? [],
        'eventSections': eventSections?.map((x) => x).toList() ?? [],
        'eventActivities': eventActivityData?.map((x) => x.toJson()).toList() ?? [],
      };

  @override
  String toString() => '$id, $userId, $title, $description, $zone, $name, $date, $startHour, $endHour, $projectId, $eventUsers, $eventSections, ';
}

class EventUser {
  EventUser({
    this.id,
    this.eventId,
    this.userId,
    this.user,
  });

  final int? id;
  final int? eventId;
  final int? userId;
  final User? user;

  factory EventUser.fromJson(Map<String, dynamic> json) => EventUser(
        id: json['id'],
        eventId: json['eventId'],
        userId: json['userId'],
        user: json['user'] == null ? null : User.fromJson(json['user']),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'eventId': eventId,
        'userId': userId,
        'user': user?.toJson(),
      };

  @override
  String toString() => '$id, $eventId, $userId, $user, ';
}

class EventData {
  int? userId;
  int? eventId;

  EventData({this.userId, this.eventId});

  // Convert the object to a map
  Map<String, dynamic> toJson() => {
        'userId': userId,
        'eventId': eventId,
      };
}

class EventActivityData {
  int? eventId;
  int? activityId;

  EventActivityData({this.eventId, this.activityId});

  // Convert the object to a map
  Map<String, dynamic> toJson() => {
        'eventId': eventId,
        'activityId': activityId,
      };
}

class ActivityElement {
  ActivityElement({
    required this.activity,
    required this.tasks,
    required this.statusCounts,
  });

  final TaskClass? activity;
  final List<Task> tasks;
  final Counts? statusCounts;

  factory ActivityElement.fromJson(Map<String, dynamic> json) => ActivityElement(
        activity: json['activity'] == null ? null : TaskClass.fromJson(json['activity']),
        tasks: json['tasks'] == null ? [] : List<Task>.from(json['tasks']!.map((x) => Task.fromJson(x))),
        statusCounts: json['statusCounts'] == null ? null : Counts.fromJson(json['statusCounts']),
      );

  Map<String, dynamic> toJson() => {
        'activity': activity?.toJson(),
        'tasks': tasks.map((x) => x?.toJson()).toList(),
        'statusCounts': statusCounts?.toJson(),
      };

  @override
  String toString() => '$activity, $tasks, $statusCounts, ';
}

class TaskClass {
  TaskClass({
     this.id,
     this.name,
     this.description,
     this.zone,
     this.status,
     this.descriptionTaskControl,
     this.evidencePath,
     this.idTaskControlStatus,
  });

  final int? id;
  final String? name;
  final String? description;
  final String? zone;
  final String? status;
  final String? descriptionTaskControl;
  final String? evidencePath;
  final int? idTaskControlStatus;

  factory TaskClass.fromJson(Map<String, dynamic> json) => TaskClass(
        id: json['id'],
        name: json['name'],
        description: json['description'],
        zone: json['zone'],
        status: json['status'],
        descriptionTaskControl: json['descriptionTaskControl'],
        evidencePath: json['evidencePath'],
        idTaskControlStatus: json['idTaskControlStatus'],
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'description': description,
        'zone': zone,
        'status': status,
      };

  @override
  String toString() => '$id, $name, $description, $zone, $status, ';
}

class Counts {
  Counts({
    required this.notTraited,
    required this.conforme,
    required this.notConforme,
  });

  final int? notTraited;
  final int? conforme;
  final int? notConforme;

  factory Counts.fromJson(Map<String, dynamic> json) => Counts(
        notTraited: json['notTraited'],
        conforme: json['conforme'],
        notConforme: json['notConforme'],
      );

  Map<String, dynamic> toJson() => {
        'notTraited': notTraited,
        'conforme': conforme,
        'notConforme': notConforme,
      };

  @override
  String toString() => '$notTraited, $conforme, $notConforme, ';
}

class Task {
  Task({
    required this.task,
    required this.taskControls,
    required this.taskControlCounts,
  });

  final TaskClass? task;
  final List<TaskClass> taskControls;
  final Counts? taskControlCounts;

  factory Task.fromJson(Map<String, dynamic> json) => Task(
        task: json['task'] == null ? null : TaskClass.fromJson(json['task']),
        taskControls: json['taskControls'] == null ? [] : List<TaskClass>.from(json['taskControls']!.map((x) => TaskClass.fromJson(x))),
        taskControlCounts: json['taskControlCounts'] == null ? null : Counts.fromJson(json['taskControlCounts']),
      );

  Map<String, dynamic> toJson() => {
        'task': task?.toJson(),
        'taskControls': taskControls.map((x) => x?.toJson()).toList(),
        'taskControlCounts': taskControlCounts?.toJson(),
      };

  @override
  String toString() => '$task, $taskControls, $taskControlCounts, ';
}
