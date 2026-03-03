class ObjectionModel {
  ObjectionModel({
    required this.objection,
    required this.userId,
    required this.pvId,
  });

  final String? objection;
  final int? userId;
  final int? pvId;

  factory ObjectionModel.fromJson(Map<String, dynamic> json)=> ObjectionModel(
      objection: json['objection'],
      userId: json['userId'],
    pvId: json['pvId'],
    );

  Map<String, dynamic> toJson() => {
    'objection': objection,
    'userId': userId,
    'pvId': pvId,
  };

}
