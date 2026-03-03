import '../../../home/data/models/project.dart';

class UserModelMapper {
  static List<User>? transformToModel(final entity) {
    try {
      if (entity != null && entity is List) {
        return entity.map((e) => User.fromJson(e)).toList();
      } else {
        return null; // or handle it accordingly based on your requirements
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
  int? organizationId;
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
    this.organizationId,
    this.userProjectPermissions,
    this.function,
  });

  User.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    firstname = json['firstname'];
    lastname = json['lastname'];
    email = json['email'];
    phone = json['phone'];
    password = json['password'];
    resetToken = json['resetToken'];
    imageId = json['imageId'];
    function = json['function'];
    image = json['image'] != null ? Image.fromJson(json['image']) : null;
    organizationId = json['organizationId'];
    if (json['userProjectPermissions'] != null) {
      userProjectPermissions = <UserProjectPermissions>[];
      json['userProjectPermissions'].forEach((v) {
        userProjectPermissions!.add(UserProjectPermissions.fromJson(v));
      });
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

    if (userProjectPermissions != null) {
      data['userProjectPermissions'] = userProjectPermissions!.map((v) => v.toJson()).toList();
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
