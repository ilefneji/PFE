import '../../../activity/activity.dart';
import '../../../login/data/models/user.dart';
import 'planning.dart';

class ProjectModelMapper {
  static List<ProjectModel>? transformToModel(final entity) {
    try {
      if (entity != null && entity is List) {
        return entity.map((e) => ProjectModel.fromJson(e)).toList();
      } else {
        return null; // or handle it accordingly based on your requirements
      }
    } catch (e) {
      rethrow;
    }
  }
}

class ProjectModel {
  int? id;
  String? name;
  String? description;
  String? startDate;
  String? endDate;
  int? budget;
  String? localisation;
  String? latitude;
  String? longitude;
  bool? isActive;
  String? color;
  String? delaiUnity;
  int? delai;
  int? parentId;
  List<ActivityProjects>? activityProjects;
  List<UserProjectPermissions>? userProjectPermissions;
  List<UserProjects>? userProjects;
  List<int>? listIdPlannings;
  List<Planning>? plannings;
  int? countofReserve;
int? organizationId;
  ProjectModel({
    this.id,
    this.name,
    this.description,
    this.startDate,
    this.endDate,
    this.budget,
    this.localisation,
    this.latitude,
    this.longitude,
    this.isActive,
    this.color,
    this.delaiUnity,
    this.delai,
    this.parentId,
    this.activityProjects,
    this.userProjectPermissions,
    this.userProjects,
    this.listIdPlannings,
    this.plannings,
    this.countofReserve,
    this.organizationId,
  });

  ProjectModel.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    name = json['name'];
    description = json['description'];
    startDate = json['startDate'];
    endDate = json['endDate'];
    budget = json['budget'];
    localisation = json['localisation'];
    latitude = json['latitude'];
    longitude = json['longitude'];
    isActive = json['isActive'];
    color = json['color'];
    delaiUnity = json['delai_unity'];
    delai = json['delai'];
    countofReserve = json['countofReserve'];
    parentId = json['parentId'];
    if (json['activityProjects'] != null) {
      activityProjects = <ActivityProjects>[];
      json['activityProjects'].forEach((v) {
        activityProjects!.add(ActivityProjects.fromJson(v));
      });
    }
    if (json['userProjectPermissions'] != null) {
      userProjectPermissions = <UserProjectPermissions>[];
      json['userProjectPermissions'].forEach((v) {
        userProjectPermissions!.add(UserProjectPermissions.fromJson(v));
      });
    }
    if (json['userProjects'] != null) {
      userProjects = <UserProjects>[];
      json['userProjects'].forEach((v) {
        userProjects!.add(UserProjects.fromJson(v));
      });
    }
    if (json['listIdPlanning'] != null) {
      listIdPlannings = json['listIdPlanning'].cast<int>();
    }
    if (json['plannings'] != null) {
      plannings = <Planning>[];
      json['plannings'].forEach((v) {
        plannings!.add(Planning.fromJson(v));
      });
    }
  }

  ProjectModel copyWith({
    int? id,
    String? name,
    String? description,
    String? startDate,
    String? endDate,
    int? budget,
    String? localisation,
    bool? isActive,
    String? color,
    String? delaiUnity,
    int? delai,
    int? parentId,
    List<ActivityProjects>? activityProjects,
    List<UserProjectPermissions>? userProjectPermissions,
    List<UserProjects>? userProjects,
    List<int>? listIdPlannings,
    List<Planning>? plannings,
    int? countofReserve,
  }) =>
      ProjectModel(
        id: id ?? this.id,
        name: name ?? this.name,
        description: description ?? this.description,
        startDate: startDate ?? this.startDate,
        endDate: endDate ?? this.endDate,
        budget: budget ?? this.budget,
        localisation: localisation ?? this.localisation,
        isActive: isActive ?? this.isActive,
        color: color ?? this.color,
        delaiUnity: delaiUnity ?? this.delaiUnity,
        delai: delai ?? this.delai,
        parentId: parentId ?? this.parentId,
        activityProjects: activityProjects ?? this.activityProjects,
        userProjectPermissions: userProjectPermissions ?? this.userProjectPermissions,
        userProjects: userProjects ?? this.userProjects,
        listIdPlannings: listIdPlannings ?? this.listIdPlannings,
        plannings: plannings ?? this.plannings,
        countofReserve: countofReserve ?? this.countofReserve,
      );

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['name'] = name;
    data['description'] = description;
    data['startDate'] = startDate;
    data['endDate'] = endDate;
    data['budget'] = budget;
    data['localisation'] = localisation;
    data['latitude'] = latitude;
    data['longitude'] = longitude;
    data['color'] = color;
    data['delai_unity'] = delaiUnity;
    data['delai'] = delai;
    data['isActive'] = isActive;
    parentId != null ? data['parentId'] = parentId : null ;
    data['activityProjects'] = activityProjects?.map((v) => v.toJson()).toList() ?? [];
    data['userProjectPermissions'] = userProjectPermissions?.map((v) => v.toJson()).toList() ?? [];
    data['userProjects'] = userProjects?.map((v) => v.toJson()).toList() ?? [];
    data['listIdPlanning'] = listIdPlannings;
    data['organizationId'] = organizationId;
    return data;
  }
}

class ActivityProjects {
  int? id;
  String? startDate;
  String? endDate;
  int? defectId;
  int? projectId;
  int? activityId;
  ActivityModel? activity;

  ActivityProjects({this.id, this.startDate, this.endDate, this.defectId, this.projectId, this.activityId, this.activity});

  ActivityProjects.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    startDate = json['startDate'];
    endDate = json['endDate'];
    defectId = json['defectId'];
    projectId = json['projectId'];
    activityId = json['activityId'];
    activity = json['activity'] != null ? ActivityModel.fromJson(json['activity']) : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['startDate'] = startDate;
    data['endDate'] = endDate;
    data['defectId'] = defectId;
    data['projectId'] = projectId;
    data['activityId'] = activityId;
    if (activity != null) {
      data['activity'] = activity!.toJson();
    }
    return data;
  }
}

class UserProjectPermissions {
  int? projectId;
  int? userId;
  List<String>? permissionSlugs;

  UserProjectPermissions({
    this.projectId,
    this.userId,
    this.permissionSlugs,
  });

  UserProjectPermissions.fromJson(Map<String, dynamic> json) {
    projectId = json['projectId'];
    userId = json['userId'];
    permissionSlugs = json['permissionSlugs'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['projectId'] = projectId;
    data['userId'] = userId;
    data['permissionSlugs'] = permissionSlugs;
    return data;
  }
}

class UserProjects {
  int? id;
  int? userId;
  String? role;
  String? status;
  int? projectId;
  User? user;

  UserProjects({this.id, this.status, this.userId, this.projectId, this.user, this.role});

  UserProjects.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    userId = json['userId'];
    status = json['status'];
    role = json['role'];
    projectId = json['projectId'];
    user = json['user'] != null ? User.fromJson(json['user']) : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['userId'] = userId;
    data['role'] = role;
    data['status'] = status;
    data['projectId'] = projectId;
    if (user != null) {
      data['user'] = user!.toJson();
    }

    return data;
  }
}

class Role {
  int? id;
  String? name;
  String? slug;

  Role({this.id, this.name, this.slug});

  Role.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    name = json['name'];
    slug = json['slug'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['name'] = name;
    data['slug'] = slug;
    return data;
  }
}
