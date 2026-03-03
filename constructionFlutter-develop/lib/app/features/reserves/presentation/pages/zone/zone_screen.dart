import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show ByteData, rootBundle;
import 'package:flutter_pdfview/flutter_pdfview.dart';
import 'package:path_provider/path_provider.dart';
import 'package:zoom_widget/zoom_widget.dart';

class PdfViewerScreen extends StatefulWidget {
  @override
  _PdfViewerScreenState createState() => _PdfViewerScreenState();
}

class _PdfViewerScreenState extends State<PdfViewerScreen> {
  late PDFViewController _pdfController;
  String? _pdfFilePath;
  List<Offset> _markerPositions = []; // Logical (widget-relative) coordinates
  double _zoom = 1.0;
  Offset _scrollOffset = Offset.zero;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadPdf();
  }

  Future<void> _loadPdf() async {
    final byteData = await rootBundle.load('assets/plan/plan.pdf');
    final file = await _writeToFile(byteData);

    setState(() {
      _pdfFilePath = file.path;
      _isLoading = false;
    });
  }

  Future<File> _writeToFile(ByteData data) async {
    final buffer = data.buffer.asUint8List();
    final directory = await getTemporaryDirectory();
    final file = File('${directory.path}/plan.pdf');
    await file.writeAsBytes(buffer, flush: true);
    return file;
  }

  void _addMarker(Offset position, Size widgetSize) {
    // Convert screen to widget-relative coordinates
    final logicalX = (position.dx - _scrollOffset.dx) / _zoom;
    final logicalY = (position.dy - _scrollOffset.dy) / _zoom;

    setState(() {
      _markerPositions.add(Offset(logicalX, logicalY)); // Store relative to widget size
    });
  }

  Widget _buildZoomablePdf(BuildContext context) {
    if (_isLoading) {
      return Center(
        child: Text(
          "Veuillez patienter, cela peut prendre du temps en raison de la taille du fichier.",
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 18, color: Colors.black),
        ),
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) => Zoom(
          maxZoomWidth: 1800,
          maxZoomHeight: 1800,
          canvasColor: Colors.grey,
          backgroundColor: Colors.orange,
          colorScrollBars: Colors.purple,
          opacityScrollBars: 0.9,
          scrollWeight: 10.0,
          centerOnScale: true,
          enableScroll: true,
          zoomSensibility: 0.05,
          onPositionUpdate: (position) {
            setState(() {
              _scrollOffset = position; // Track scroll position
            });
          },
          onScaleUpdate: (scale, zoom) {
            setState(() {
              _zoom = zoom; // Track zoom level
            });
          },
          child: Stack(
            children: [
              PDFView(
                gestureRecognizers: null,
                filePath: _pdfFilePath,
                onViewCreated: (PDFViewController pdfViewController) {
                  _pdfController = pdfViewController;
                },
              ),
              ..._buildMarkers(constraints.biggest), // Render markers dynamically
            ],
          ),
        ),
    );
  }

  List<Widget> _buildMarkers(Size widgetSize) {
    return _markerPositions.map((marker) {
      // Convert widget-relative coordinates to screen position
      final screenX = marker.dx * _zoom + _scrollOffset.dx;
      final screenY = marker.dy * _zoom + _scrollOffset.dy;

      return Positioned(
        left: screenX,
        top: screenY,
        child: Icon(
          Icons.location_on,
          color: Colors.red,
          size: 30,
        ),
      );
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Zoomable PDF Viewer')),
      body: GestureDetector(
        onLongPressStart: (details) {
          final RenderBox renderBox = context.findRenderObject() as RenderBox;
          final localPosition = renderBox.globalToLocal(details.globalPosition);
          _addMarker(localPosition, renderBox.size); // Use widget size for scaling
        },
        child: _buildZoomablePdf(context),
      ),
    );
  }
}
