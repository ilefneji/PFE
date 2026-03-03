import 'package:flutter/material.dart';

class MarkerModel {
  final int id;
  final int pageNumber;
  final Offset position;

  MarkerModel({
    required this.id,
    required this.pageNumber,
    required this.position,
  });

  factory MarkerModel.fromJson(Map<String, dynamic> json) {
    return MarkerModel(
      id: json['id'] as int,
      pageNumber: json['pageNumber'] as int,
      position: Offset(
        (json['positionX'] as num).toDouble(),
        (json['positionY'] as num).toDouble(), 
      ),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id, 
      'pageNumber': pageNumber,
      'positionX': position.dx,
      'positionY': position.dy,
    };
  }

  @override
  String toString() {
    return 'MarkerModel(id: $id, pageNumber: $pageNumber, position: $position)';
  }
}
