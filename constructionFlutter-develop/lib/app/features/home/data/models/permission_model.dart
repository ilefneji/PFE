class PermissionProjectModel {
  PermissionProjectModel({
    this.projectName,
    this.permissionSlugs,
    this.idOwner,
  });

  final String? projectName;
  final List<String>? permissionSlugs;
  final int? idOwner;

  factory PermissionProjectModel.fromJson(Map<String, dynamic> json) =>
      PermissionProjectModel(
        projectName: json['projectName'],
        idOwner: json['idOwner'],
        permissionSlugs: json['permissionSlugs'] == null
            ? []
            : List<String>.from(json['permissionSlugs']!.map((x) => x)),
      );

  Map<String, dynamic> toJson() => {
        'projectName': projectName,
        'idOwner': idOwner,
        'permissionSlugs': permissionSlugs?.map((x) => x).toList(),
      };
}
