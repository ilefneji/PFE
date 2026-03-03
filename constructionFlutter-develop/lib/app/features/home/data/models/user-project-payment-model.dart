class UserProjectPaymentModelMapper {
  static List<UserProjectPaymentModel>? transformToModel(final entity) {
    try {
      if (entity != null && entity is List) {
        return entity.map((e) => UserProjectPaymentModel.fromJson(e)).toList();
      } else {
        return null; // or handle it accordingly based on your requirements
      }
    } catch (e) {
      rethrow;
    }
  }
}


  class UserProjectPaymentModel {
  UserProjectPaymentModel({
  required this.projectId,
  required this.month,
  required this.year,
  });

  final int? projectId;
  final int? month;
  final int? year;

  factory UserProjectPaymentModel.fromJson(Map<String, dynamic> json){
  return UserProjectPaymentModel(
  projectId: json["projectId"],
  month: json["month"],
  year: json["year"],
  );
  }

  Map<String, dynamic> toJson() => {
  "projectId": projectId,
  "month": month,
  "year": year,
  };

  }
