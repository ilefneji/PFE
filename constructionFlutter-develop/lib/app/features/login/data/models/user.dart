import '../../../home/data/models/project.dart';

class UserModelMapper {
  static List<User>? transformToModel(final entity) {
    try {
      if (entity != null && entity is List) {
        return entity.map((e) => User.fromJson(e)).toList();
      } else {
        return null;
      }
    } catch (e) {
      rethrow;
    }
  }
}

class UserModel {
  User? user;
  String? token;

  UserModel({this.user, this.token});

  UserModel.fromJson(Map<String, dynamic> json) {
    user = json['user'] != null ? User.fromJson(json['user']) : null;
    token = json['token'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    if (user != null) {
      data['user'] = user!.toJson();
    }
    data['token'] = token;
    return data;
  }
}

class User {
  int? id;
  String? firstname;
  String? lastname;
  String? email;
  String? phone;
  String? password;
  String? resetToken;
  String? function;
  int? imageId;
  Image? image;
  Organization? organization;
  int? organizationId;
  bool? isActive;
  List<UserProjectPermissions>? userProjectPermissions;

  User({
    this.id,
    this.firstname,
    this.lastname,
    this.email,
    this.phone,
    this.password,
    this.resetToken,
    this.imageId,
    this.image,
    this.organization,
    this.organizationId,
    this.userProjectPermissions,
    this.function,
    this.isActive,
  });

  User.fromJson(Map<String, dynamic> json) {
    id = json['id'] as int?;
    firstname = json['firstname'] as String?;
    lastname = json['lastname'] as String?;
    email = json['email'] as String?;
    phone = json['phone'] as String?;
    password = json['password'] as String?;
    resetToken = json['resetToken'] as String?;
    imageId = json['imageId'] as int?;
    function = json['function'] as String?;
    isActive = json['isActive'] as bool?;

    image = json['image'] != null
        ? Image.fromJson(json['image'].cast<String, dynamic>())
        : null;

    organizationId = json['organizationId'] as int?;

    organization = json['organization'] != null
        ? Organization.fromJson(json['organization'].cast<String, dynamic>())
        : null;

    if (json['userProjectPermissions'] != null &&
        json['userProjectPermissions'] is List) {
      userProjectPermissions = (json['userProjectPermissions'] as List)
          .map((v) =>
              UserProjectPermissions.fromJson(v as Map<String, dynamic>))
          .toList();
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['firstname'] = firstname;
    data['lastname'] = lastname;
    data['email'] = email;
    data['phone'] = phone;
    data['password'] = password;
    data['resetToken'] = resetToken;
    data['imageId'] = imageId;
    data['function'] = function;
    data['organizationId'] = organizationId;
    data['isActive'] = isActive;

    if (image != null) {
      data['image'] = image!.toJson();
    }

    if (organization != null) {
      data['organization'] = organization!.toJson();
    }

    if (userProjectPermissions != null) {
      data['userProjectPermissions'] =
          userProjectPermissions!.map((v) => v.toJson()).toList();
    }

    return data;
  }
}

class Image {
  int? id;
  String? path;

  Image({this.id, this.path});

  Image.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    path = json['path'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['path'] = path;
    return data;
  }
}

class Organization {
  Organization({
    this.id,
    this.name,
    this.organismeType,
  });

  final int? id;
  final String? name;

  /// DB column: organismeType
  final String? organismeType;

  factory Organization.fromJson(Map<String, dynamic> json) {
    // ✅ tolerate multiple backend keys (very common issue)
    final dynamic rawType =
        json['organismeType'] ?? json['organismType'] ?? json['type'] ?? json['organisme_type'];

    return Organization(
      id: json['id'],
      name: json['name'],
      organismeType: rawType?.toString(),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'organismeType': organismeType,
      };

  @override
  String toString() => '$id, $name, $organismeType';
}