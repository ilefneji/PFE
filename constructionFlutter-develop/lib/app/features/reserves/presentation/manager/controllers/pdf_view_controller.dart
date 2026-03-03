import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../domain/models/marker_model.dart';

class PDFViewController extends GetxController {
  final markers = <MarkerModel>[].obs;
  final Map<int, Size> pageSizes = {};

  void setPageSize(int pageNumber, Size size) {
    pageSizes[pageNumber] = size;
  }

  void setInitialMarkers(List<MarkerModel> initialMarkers) {
    markers.clear();
    markers.addAll(initialMarkers);
  }

  void addMarker(int pageNumber, Offset position) {
    print('hello');
    final marker = MarkerModel(
      id: DateTime.now().millisecondsSinceEpoch,
      pageNumber: pageNumber,
      position: position,
    );
    print(marker.toJson());
    markers.add(marker);
  }

  void updateMarkerPosition(int id, int pageNumber, Offset position) {
    final index = markers.indexWhere((marker) => marker.id == id);
    if (index != -1) {
      markers[index] = MarkerModel(
        id: id,
        pageNumber: pageNumber,
        position: position,
      );
    }
  }

  void removeMarker(String id) {
    markers.removeWhere((marker) => marker.id == id);
  }

  void clearMarkers() {
    markers.clear();
  }
}
