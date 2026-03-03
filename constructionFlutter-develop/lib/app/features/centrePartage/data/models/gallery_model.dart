
class GalleryModelMapper {
  static List<GalleryModel>? transformToModel(final entity) {
    try {
      if (entity != null && entity is List) {
        return entity.map((e) => GalleryModel.fromJson(e)).toList();
      } else {
        return null; // or handle it accordingly based on your requirements
      }
    } catch (e) {
      print(e);
      rethrow;
    }
  }
}
class GalleryModel {
  GalleryModel({
    required this.id,
    required this.path,
    required this.name,
    required this.createdAt,
    required this.updatedAt,
    required this.reserve,
  });

  final int? id;
  final String? path;
  final String? name;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final Reserve? reserve;

  factory GalleryModel.fromJson(Map<String, dynamic> json)=> GalleryModel(
      id: json['id'],
      path: json['path'],
      name: json['name'],
      createdAt: DateTime.tryParse(json['createdAt'] ?? ''),
      updatedAt: DateTime.tryParse(json['updatedAt'] ?? ''),
      reserve: json['reserve'] == null ? null : Reserve.fromJson(json['reserve']),
    );

  Map<String, dynamic> toJson() => {
    'id': id,
    'path': path,
    'name': name,
    'createdAt': createdAt?.toIso8601String(),
    'updatedAt': updatedAt?.toIso8601String(),
    'reserve': reserve?.toJson(),
  };

}

class Reserve {
  Reserve({
    required this.id,
    required this.nom,
    required this.createdAt,
    required this.user,
  });

  final int? id;
  final String? nom;
  final DateTime? createdAt;
  final User? user;

  factory Reserve.fromJson(Map<String, dynamic> json)=> Reserve(
      id: json['id'],
      nom: json['nom'],
      createdAt: DateTime.tryParse(json['createdAt'] ?? ''),
      user: json['user'] == null ? null : User.fromJson(json['user']),
    );

  Map<String, dynamic> toJson() => {
    'id': id,
    'nom': nom,
    'createdAt': createdAt?.toIso8601String(),
    'user': user?.toJson(),
  };

}

class User {
  User({
    required this.id,
    required this.firstname,
    required this.lastname,
  });

  final int? id;
  final String? firstname;
  final String? lastname;

  factory User.fromJson(Map<String, dynamic> json)=> User(
      id: json['id'],
      firstname: json['firstname'],
      lastname: json['lastname'],
    );

  Map<String, dynamic> toJson() => {
    'id': id,
    'firstname': firstname,
    'lastname': lastname,
  };

}
