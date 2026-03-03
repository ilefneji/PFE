class SubscriptionModel {
  SubscriptionModel({
    required this.id,
    required this.subscriptionId,
    required this.amount,
    required this.paymentDate,
    required this.paymentMethod,
    required this.paymentRef,
    required this.notes,
    required this.createdAt,
    required this.updatedAt,
    required this.subscription,
  });

  final int? id;
  final int? subscriptionId;
  final int? amount;
  final DateTime? paymentDate;
  final String? paymentMethod;
  final String? paymentRef;
  final String? notes;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final Subscription? subscription;

  factory SubscriptionModel.fromJson(Map<String, dynamic> json){
    return SubscriptionModel(
      id: json["id"],
      subscriptionId: json["subscriptionId"],
      amount: json["amount"],
      paymentDate: DateTime.tryParse(json["paymentDate"] ?? ""),
      paymentMethod: json["paymentMethod"],
      paymentRef: json["paymentRef"],
      notes: json["notes"],
      createdAt: DateTime.tryParse(json["createdAt"] ?? ""),
      updatedAt: DateTime.tryParse(json["updatedAt"] ?? ""),
      subscription: json["subscription"] == null ? null : Subscription.fromJson(json["subscription"]),
    );
  }

  Map<String, dynamic> toJson() => {
    "id": id,
    "subscriptionId": subscriptionId,
    "amount": amount,
    "paymentDate": paymentDate?.toIso8601String(),
    "paymentMethod": paymentMethod,
    "paymentRef": paymentRef,
    "notes": notes,
    "createdAt": createdAt?.toIso8601String(),
    "updatedAt": updatedAt?.toIso8601String(),
    "subscription": subscription?.toJson(),
  };

}

class Subscription {
  Subscription({
    required this.id,
    required this.projectId,
    required this.month,
    required this.price,
    required this.priceTotal,
    required this.year,
    required this.status,
    required this.konnectIdPaiment,
    required this.userIds,
    required this.project,
    required this.subscriptionUsers,
  });

  final int? id;
  final int? projectId;
  final int? month;
  final int? price;
  final int? priceTotal;
  final int? year;
  final String? status;
  final String? konnectIdPaiment;
  final List<int> userIds;
  final Project? project;
  final List<SubscriptionUser> subscriptionUsers;

  factory Subscription.fromJson(Map<String, dynamic> json){
    return Subscription(
      id: json["id"],
      projectId: json["projectId"],
      month: json["month"],
      price: json["price"],
      priceTotal: json["priceTotal"],
      year: json["year"],
      status: json["status"],
      konnectIdPaiment: json["konnectIdPaiment"],
      userIds: json["userIds"] == null ? [] : List<int>.from(json["userIds"]!.map((x) => x)),
      project: json["project"] == null ? null : Project.fromJson(json["project"]),
      subscriptionUsers: json["subscriptionUsers"] == null ? [] : List<SubscriptionUser>.from(json["subscriptionUsers"]!.map((x) => SubscriptionUser.fromJson(x))),
    );
  }

  Map<String, dynamic> toJson() => {
    "id": id,
    "projectId": projectId,
    "month": month,
    "price": price,
    "priceTotal": priceTotal,
    "year": year,
    "status": status,
    "konnectIdPaiment": konnectIdPaiment,
    "userIds": userIds.map((x) => x).toList(),
    "project": project?.toJson(),
    "subscriptionUsers": subscriptionUsers.map((x) => x?.toJson()).toList(),
  };

}

class Project {
  Project({
    required this.id,
    required this.name,
    required this.color,
    required this.description,
    required this.startDate,
    required this.endDate,
    required this.budget,
    required this.localisation,
    required this.latitude,
    required this.longitude,
    required this.delai,
    required this.delaiUnity,
    required this.imageId,
    required this.parentId,
    required this.isActive,
    required this.createdAt,
  });

  final int? id;
  final String? name;
  final String? color;
  final String? description;
  final DateTime? startDate;
  final DateTime? endDate;
  final int? budget;
  final String? localisation;
  final String? latitude;
  final String? longitude;
  final int? delai;
  final String? delaiUnity;
  final dynamic imageId;
  final dynamic parentId;
  final bool? isActive;
  final DateTime? createdAt;

  factory Project.fromJson(Map<String, dynamic> json){
    return Project(
      id: json["id"],
      name: json["name"],
      color: json["color"],
      description: json["description"],
      startDate: DateTime.tryParse(json["startDate"] ?? ""),
      endDate: DateTime.tryParse(json["endDate"] ?? ""),
      budget: json["budget"],
      localisation: json["localisation"],
      latitude: json["latitude"],
      longitude: json["longitude"],
      delai: json["delai"],
      delaiUnity: json["delai_unity"],
      imageId: json["imageId"],
      parentId: json["parentId"],
      isActive: json["isActive"],
      createdAt: DateTime.tryParse(json["createdAt"] ?? ""),
    );
  }

  Map<String, dynamic> toJson() => {
    "id": id,
    "name": name,
    "color": color,
    "description": description,
    "startDate": startDate?.toIso8601String(),
    "endDate": endDate?.toIso8601String(),
    "budget": budget,
    "localisation": localisation,
    "latitude": latitude,
    "longitude": longitude,
    "delai": delai,
    "delai_unity": delaiUnity,
    "imageId": imageId,
    "parentId": parentId,
    "isActive": isActive,
    "createdAt": createdAt?.toIso8601String(),
  };

}

class SubscriptionUser {
  SubscriptionUser({
    required this.id,
    required this.userId,
    required this.subscriptionId,
    required this.isPaid,
    required this.createdAt,
    required this.updatedAt,
    required this.user,
  });

  final int? id;
  final int? userId;
  final int? subscriptionId;
  final bool? isPaid;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final User? user;

  factory SubscriptionUser.fromJson(Map<String, dynamic> json){
    return SubscriptionUser(
      id: json["id"],
      userId: json["userId"],
      subscriptionId: json["subscriptionId"],
      isPaid: json["isPaid"],
      createdAt: DateTime.tryParse(json["createdAt"] ?? ""),
      updatedAt: DateTime.tryParse(json["updatedAt"] ?? ""),
      user: json["user"] == null ? null : User.fromJson(json["user"]),
    );
  }

  Map<String, dynamic> toJson() => {
    "id": id,
    "userId": userId,
    "subscriptionId": subscriptionId,
    "isPaid": isPaid,
    "createdAt": createdAt?.toIso8601String(),
    "updatedAt": updatedAt?.toIso8601String(),
    "user": user?.toJson(),
  };

}

class User {
  User({
    required this.id,
    required this.firstname,
    required this.lastname,
    required this.email,
    required this.phone,
    required this.password,
    required this.resetCode,
    required this.function,
    required this.activationCode,
    required this.isActive,
    required this.isConfirmed,
    required this.resetToken,
    required this.deviceToken,
    required this.imageId,
    required this.organizationId,
    required this.deactivatedAt,
    required this.deletionScheduledAt,
  });

  final int? id;
  final dynamic firstname;
  final dynamic lastname;
  final String? email;
  final dynamic phone;
  final String? password;
  final dynamic resetCode;
  final dynamic function;
  final String? activationCode;
  final bool? isActive;
  final dynamic isConfirmed;
  final dynamic resetToken;
  final String? deviceToken;
  final int? imageId;
  final dynamic organizationId;
  final dynamic deactivatedAt;
  final dynamic deletionScheduledAt;

  factory User.fromJson(Map<String, dynamic> json){
    return User(
      id: json["id"],
      firstname: json["firstname"],
      lastname: json["lastname"],
      email: json["email"],
      phone: json["phone"],
      password: json["password"],
      resetCode: json["resetCode"],
      function: json["function"],
      activationCode: json["activationCode"],
      isActive: json["isActive"],
      isConfirmed: json["isConfirmed"],
      resetToken: json["resetToken"],
      deviceToken: json["deviceToken"],
      imageId: json["imageId"],
      organizationId: json["organizationId"],
      deactivatedAt: json["deactivatedAt"],
      deletionScheduledAt: json["deletionScheduledAt"],
    );
  }

  Map<String, dynamic> toJson() => {
    "id": id,
    "firstname": firstname,
    "lastname": lastname,
    "email": email,
    "phone": phone,
    "password": password,
    "resetCode": resetCode,
    "function": function,
    "activationCode": activationCode,
    "isActive": isActive,
    "isConfirmed": isConfirmed,
    "resetToken": resetToken,
    "deviceToken": deviceToken,
    "imageId": imageId,
    "organizationId": organizationId,
    "deactivatedAt": deactivatedAt,
    "deletionScheduledAt": deletionScheduledAt,
  };

}
