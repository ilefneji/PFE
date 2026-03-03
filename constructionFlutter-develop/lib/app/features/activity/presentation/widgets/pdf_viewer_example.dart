import 'package:flutter/material.dart';
import '../../../../features/reserves/presentation/widgets/web_pdf_viewer.dart';

class PDFViewerExample extends StatelessWidget {
  final String pdfUrl;
  
  const PDFViewerExample({
    Key? key,
    required this.pdfUrl,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('PDF Viewer'),
      ),
      body: Container(
        width: double.infinity,
        height: double.infinity,
        child: WebPDFViewer(
          pdfUrl: pdfUrl,
          enableZoom: false, // Disable zoom functionality
          showAppBar: true,
        ),
      ),
    );
  }
}
