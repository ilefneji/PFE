
import 'package:flutter/material.dart';

class PDFMarker {
  final String id;
  final int pageNumber;
  final Offset pagePosition;
  final bool isSelected;

  PDFMarker({
    required this.id,
    required this.pageNumber,
    required this.pagePosition,
    this.isSelected = false,
  });

  PDFMarker copyWith({
    String? id,
    int? pageNumber,
    Offset? pagePosition,
    bool? isSelected,
  }) {
    return PDFMarker(
      id: id ?? this.id,
      pageNumber: pageNumber ?? this.pageNumber,
      pagePosition: pagePosition ?? this.pagePosition,
      isSelected: isSelected ?? this.isSelected,
    );
  }

  // Convert marker to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'pageNumber': pageNumber,
      'x': pagePosition.dx,
      'y': pagePosition.dy,
      'isSelected': isSelected,
    };
  }

  // Create marker from JSON
  factory PDFMarker.fromJson(Map<String, dynamic> json) {
    return PDFMarker(
      id: json['id'] as String,
      pageNumber: json['pageNumber'] as int,
      pagePosition: Offset(
        (json['x'] as num).toDouble(),
        (json['y'] as num).toDouble(),
      ),
      isSelected: json['isSelected'] as bool? ?? false,
    );
  }

  @override
  String toString() {
    return 'PDFMarker(id: $id, pageNumber: $pageNumber, position: $pagePosition, isSelected: $isSelected)';
  }
}
