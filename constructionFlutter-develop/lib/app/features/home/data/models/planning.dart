class Planning {
  int? id;
  String? name;
  String? description;
  bool? isActive;
  int? parentId;
  int? fileId;
  int? projectId;

  Planning({
    this.id,
    this.name,
    this.description,
    this.isActive,
    this.parentId,
    this.fileId,
    this.projectId,
  });

  Planning.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    name = json['name'];
    description = json['description'];
    isActive = json['isActive'];
    parentId = json['parentId'];
    fileId = json['fileId'];
    projectId = json['projectId'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['name'] = name;
    data['description'] = description;
    data['isActive'] = isActive;
    data['parentId'] = parentId;
    data['fileId'] = fileId;
    data['projectId'] = projectId;
    return data;
  }
}
