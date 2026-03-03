class ConfigModelMapper {
  static ConfigModel? transformToModel(final entity) {
    try {
      if (entity != null && entity is Map<String, dynamic>) {
        return ConfigModel.fromJson(entity);
      } else {
        return null; // or handle it accordingly based on your requirements
      }
    } catch (e) {
      rethrow;
    }
  }
}

class ConfigModel {
  int? id;
  double? priceSubscription;
  String? createdAt;
  String? updatedAt;

  ConfigModel({
    this.id,
    this.priceSubscription,
    this.createdAt,
    this.updatedAt,
  });

  ConfigModel.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    priceSubscription = json['priceSubscription']?.toDouble();
    createdAt = json['createdAt'];
    updatedAt = json['updatedAt'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['priceSubscription'] = priceSubscription;
    data['createdAt'] = createdAt;
    data['updatedAt'] = updatedAt;
    return data;
  }
}
