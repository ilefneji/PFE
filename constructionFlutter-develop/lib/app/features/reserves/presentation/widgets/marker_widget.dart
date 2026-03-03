import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../manager/controllers/pdf_view_controller.dart';
import '../models/pdf_marker.dart';

class MarkerWidget extends StatelessWidget {
  final PDFMarker marker;
  final Function(Offset) onDragEnd;
  final VoidCallback onTap;
  final VoidCallback onLongPress;

  const MarkerWidget({
    super.key,
    required this.marker,
    required this.onDragEnd,
    required this.onTap,
    required this.onLongPress,
  });

  @override
  Widget build(BuildContext context) => GestureDetector(
      onTap: onTap,
      onLongPress: onLongPress,
      child: Draggable(
        feedback: _buildMarkerIcon(true),
        childWhenDragging: Container(),
        onDragEnd: (details) {
          onDragEnd(details.offset);
        },
        child: _buildMarkerIcon(marker.isSelected),
      ),
    );

  Widget _buildMarkerIcon(bool isSelected) {
    return Container(
      width: 24,
      height: 24,
      decoration: BoxDecoration(
        color: isSelected ? Colors.blue : Colors.red,
        shape: BoxShape.circle,
        border: Border.all(
          color: Colors.white,
          width: 2,
        ),
        boxShadow: isSelected ? [
          BoxShadow(
            color: Colors.black.withOpacity(0.3),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ] : null,
      ),
      child: Center(
        child: Icon(
          Icons.location_on,
          color: Colors.white,
          size: 16,
        ),
      ),
    );
  }
}
