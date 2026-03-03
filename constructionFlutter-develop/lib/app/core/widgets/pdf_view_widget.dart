import 'dart:io';

import 'package:dio/dio.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_pdfview/flutter_pdfview.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';

import '../../config/base_url_config.dart';
import '../core.dart';

class PDFViewer extends StatefulWidget {
  final int? id;
  final String? pdfUrl;
 final  bool isPvView ;

  const PDFViewer({this.id, this.pdfUrl,this.isPvView = false, super.key});

  @override
  _PDFViewerState createState() => _PDFViewerState();
}

class _PDFViewerState extends State<PDFViewer> {
  String? localFilePath;
  bool isLoading = true;
  int currentPage = 0;
  int totalPages = 0;
  late PDFViewController _pdfViewController;

  @override
  void initState() {
    super.initState();
    if (widget.id != null) {
      _downloadAndDisplayPdfFromId(widget.id!);
    } else if (widget.pdfUrl != null) {
      _downloadAndDisplayPdfFromUrl(widget.pdfUrl!);
    } else {
      setState(() {
        isLoading = false;
      });
    }
  }

  // Function to download PDF from the /pvs/print/{id} API
  Future<void> _downloadAndDisplayPdfFromId(int id) async {
    try {
      final dio = Dio();
      final String url = widget.isPvView ? '${BaseUrlConfig.getBaseUrl}/pv-comment/print/$id': '${BaseUrlConfig.getBaseUrl}/pvs/print/$id';
print(url);
      final dir = await getTemporaryDirectory();
      final filePath = '${dir.path}/temp.pdf';

      final Options options = Options(
        headers: {
          HttpHeaders.authorizationHeader: 'Bearer ${injector<HiveHelper>().getToken()}',
        },
        responseType: ResponseType.bytes,
      );

      final response = await dio.get(url, options: options);

      if (response.statusCode == 200) {
        final file = File(filePath);
        await file.writeAsBytes(response.data);

        setState(() {
          localFilePath = filePath;
          isLoading = false;
        });
      } else {
        throw Exception('Failed to download PDF: ${response.statusCode}');
      }
    } catch (e) {
      print("Error downloading PDF: $e");
      setState(() {
        isLoading = false;
      });
    }
  }

  // Function to download PDF from the provided pdfUrl
  Future<void> _downloadAndDisplayPdfFromUrl(String pdfUrl) async {
    try {
      final dir = await getTemporaryDirectory();
      final filePath = '${dir.path}/temp.pdf';

      final response = await http.get(Uri.parse(pdfUrl));

      if (response.statusCode == 200) {
        final file = File(filePath);
        await file.writeAsBytes(response.bodyBytes);

        setState(() {
          localFilePath = filePath;
          isLoading = false;
        });
      } else {
        throw Exception("Failed to download PDF: ${response.statusCode}");
      }
    } catch (e) {
      print("Error downloading PDF: $e");
      setState(() {
        isLoading = false;
      });
    }
  }

  // Function to download the PDF to the device
  Future<void> _downloadPdf() async {
    if (localFilePath != null) {
      try {
        // Open the folder picker to choose the location to save the file
        final result = await FilePicker.platform.pickFiles();

        if (result != null) {
          // Get the folder path where the user wants to save the file
          final savePath = '${result.paths.first}/downloaded_pdf.pdf';

          // Copy the file to the user-selected directory
          final file = File(localFilePath!);
          await file.copy(savePath);

          // Show success message
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('PDF téléchargé à $savePath')),
          );
        }
      } catch (e) {
        print("Erreur lors du téléchargement du PDF: $e");
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Échec du téléchargement du PDF')),
        );
      }
    }
  }

  // Callback for page change
  void _onPageChanged(int page, int total) {
    setState(() {
      currentPage = page + 1;
      totalPages = total;
    });
  }

  @override
  Widget build(BuildContext context) => SafeArea(
        child: Scaffold(
          body: isLoading
              ? const Center(child: LoadingWidget())
              : localFilePath != null
                  ? Stack(
                      children: [
                        // Use SingleChildScrollView to allow vertical scrolling
                        SingleChildScrollView(
                          // Add bottom padding so the floating download button doesn't cover PDF content
                          padding: const EdgeInsets.only(bottom: 96.0),
                          child: Column(
                            children: [
                              SizedBox(
                                height: MediaQuery.of(context).size.height - 80, // Reduced height to prevent overflow
                              child: PDFView(
                                enableSwipe: true,
                                swipeHorizontal: true,
                                autoSpacing: false,
                                pageFling: true,
                                pageSnap: true,
                                fitPolicy: FitPolicy.BOTH,
                                filePath: localFilePath,
                                onViewCreated: (controller) {
                                  _pdfViewController = controller;
                                  controller.getPageCount().then((count) {
                                    setState(() {
                                      totalPages = count! - 1;
                                    });
                                  });
                                },
                                onError: (error) {
                                  print("PDFView error: ${error.toString()}");
                                },
                                onPageError: (page, error) {
                                  print("PDF page error: $page - ${error.toString()}");
                                },
                                onPageChanged: (page, total) => _onPageChanged(page!, total!),
                              ),
                            ),
                          ],
                        ),
                      ),
                        Positioned(
                          top: 16.0,
                          right: 16.0,
                          child: Row(
                            children: [
                              Text(
                                'Page $currentPage/$totalPages',
                                style: TextStyle(fontSize: 16, color: Colors.black),
                              ),
                              FloatingActionButton(
                                mini: true,
                                backgroundColor: Colors.red,
                                onPressed: () {
                                  Navigator.of(context).pop();
                                },
                                child: const Icon(Icons.close, color: Colors.white),
                              ),
                            ],
                          ),
                        ),
                        Positioned(
                          bottom: 16.0,
                          left: 16.0,
                          right: 16.0,
                          child: CustomButton(
                            title: 'Télécharger',
                            onPressed: _downloadPdf,
                          ),
                        ),
                      ],
                    )
                  : const Center(child: Text("Failed to load PDF")),
        ),
      );
}
