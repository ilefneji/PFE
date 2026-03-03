import '../../../../core/helpers/helpers.dart';
import '../../../home/data/models/project.dart';

class SubscriptionModelMapper {
  static List<SubscriptionModel>? transformToModel(final entity) {
    try {
      if (entity != null && entity is List) {
        return entity.map((e) => SubscriptionModel.fromJson(e)).toList();
      } else {
        return null; // or handle it accordingly based on your requirements
      }
    } catch (e) {
      rethrow;
    }
  }
}

class SubscriptionModel {
  SubscriptionModel({
    required this.id,
    required this.projectId,
    required this.organizationId,
    required this.konnectIdPaiment,
    required this.month,
    required this.year,
    required this.status,
    required this.project,
    this.monthName,
    this.price,
  });

  final int? id;
  final int? projectId;
  final int? organizationId;
  final String? konnectIdPaiment;
  final int? month;
  final int? price;
  final int? year;
  final String? status;
  final ProjectModel? project;
  final String? monthName; // New field for month name

  factory SubscriptionModel.fromJson(Map<String, dynamic> json) =>
      SubscriptionModel(
        id: json['id'],
        projectId: json['projectId'],
        organizationId: json['organizationId'],
        konnectIdPaiment: json['konnectIdPaiment'],
        month: json['month'],
        year: json['year'],
        price: json['price'],
        status: json['status'],
        project: json['project'] == null
            ? null
            : ProjectModel.fromJson(json['project']),
        monthName: json['month'] != null
            ? Helper.getMonthName(json['month'])
            : null, // Set month name
      );
}
class UserSubscriptionModel {
  UserSubscriptionModel({
    required this.userId,
    required this.projectId,
    required this.month,
    required this.year,
    required this.isPaidComplete,
    required this.nbStakeholderPaid,
    required this.paymentMethod,
    required this.paymentRef,
    required this.notes,
  });

  final int? userId;
  final int? projectId;
  final int? month;
  final int? year;
  final bool? isPaidComplete;
  final int? nbStakeholderPaid;
  final String? paymentMethod;
  final String? paymentRef;
  final String? notes;

  factory UserSubscriptionModel.fromJson(Map<String, dynamic> json)=> UserSubscriptionModel(
      userId: json['userId'],
      projectId: json['projectId'],
      month: json['month'],
      year: json['year'],
      isPaidComplete: json['isPaidComplete'],
      nbStakeholderPaid: json['nbStakeholderPaid'],
      paymentMethod: json['paymentMethod'],
      paymentRef: json['paymentRef'],
      notes: json['notes'],
    );

  Map<String, dynamic> toJson() => {
    'userId': userId,
    'projectId': projectId,
    'month': month,
    'year': year,
    'isPaidComplete': isPaidComplete,
    'nbStakeholderPaid': nbStakeholderPaid,
    'paymentMethod': paymentMethod,
    'paymentRef': paymentRef,
    'notes': notes,
  };

  UserSubscriptionModel copyWith({
    int? userId,
    int? projectId,
    int? month,
    int? year,
    bool? isPaidComplete,
    int? nbStakeholderPaid,
    String? paymentMethod,
    String? paymentRef,
    String? notes,
  }) => UserSubscriptionModel(
      userId: userId ?? this.userId,
      projectId: projectId ?? this.projectId,
      month: month ?? this.month,
      year: year ?? this.year,
      isPaidComplete: isPaidComplete ?? this.isPaidComplete,
      nbStakeholderPaid: nbStakeholderPaid ?? this.nbStakeholderPaid,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      paymentRef: paymentRef ?? this.paymentRef,
      notes: notes ?? this.notes,
    );

}
