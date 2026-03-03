import 'dart:async';
import 'dart:io';

import 'package:constructionflutter/app/core/helpers/helpers.dart';
import 'package:constructionflutter/app/core/widgets/pdf_view_widget.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_pdfview/flutter_pdfview.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';

import '../../../../../config/app_colors.dart';
import '../../../../../config/app_text_styles.dart';
import '../../../../../config/base_url_config.dart';
import '../../../../../core/enums/enums.dart';
import '../../../../../core/helpers/hive_helper.dart';
import '../../../../../core/services/injector.dart';
import '../../../../home/presentation/manager/controllers/home_controller.dart';
import '../../../data/models/zone_model.dart';
import '../../../data/repositories/zone_repo.dart';

class ZoneController extends GetxController with StateMixin<List<ZoneModel>> {
  final RxList<ZoneModel> zoneList = <ZoneModel>[].obs;
  RxBool isLoading = false.obs;
  final RxList<XFile> files = <XFile>[].obs;
  final RxBool isFileUploaded = false.obs;

  String path = '';
  String size = '';
  int fileId = -1;
  /// Form keys for each step in the project creation process
  final GlobalKey<FormState> step1FormKey = GlobalKey<FormState>();

  /// Text editing controllers for project details
  TextEditingController zoneNameController = TextEditingController();
  TextEditingController zoneDescriptionController = TextEditingController();

  @override
  Future<void> onInit() async {
    super.onInit();
    // Optionally fetch all zones for a default projectId here
     await getAllZones(); // Uncomment and provide a projectId if needed
     resetFileState();
  }
  
  void resetFileState() {
    files.clear();
    isFileUploaded.value = false;
    path = '';
    size = '';
    fileId = -1;
  }
  Future<void> addZone({required BuildContext context}) async {
    isLoading.toggle();

    try {

      final result = await injector<ZoneRepoImpl>().addZone(
        ZoneModel(
          name:  zoneNameController.text,
          description: zoneDescriptionController.text,
          projectId: Get.find<HomeController>().projectModel.id,
          fileId: fileId, // Assuming you want to use the first file
        )
      );
      await result.fold(
            (l) {
          Helper.showSnackBar(l.message, context, SnackBarType.error);
        },
            (r) async {
          Helper.showSnackBar('Votre Zone a été crée avec succés', context, SnackBarType.success);
          Get.back();
          // Refresh zones after adding
          await getAllZones();
        },
      );
    } catch (e) {
      Get.snackbar('Error', 'Error during logging in: $e');
    } finally {
      isLoading.toggle(); // This will stop the loading spinner
    }

  }

  /// Fetch all zones for a given project and update RxList and state
  Future<void> getAllZones() async {
    isLoading.value = true;
    try {
      final result = await injector<ZoneRepoImpl>().getAllZoneByProjectId(Get.find<HomeController>().projectModel.id ?? -1);
      result.fold(
        (failure) {
          change(null, status: RxStatus.error(failure.message));
        },
        (zones) {
          zoneList.assignAll(zones ?? []);
          if (zoneList.isEmpty) {
            change([], status: RxStatus.empty());
          } else {
            change(zoneList, status: RxStatus.success());
          }
        },
      );
    } catch (e) {
      change(null, status: RxStatus.error('Erreur lors de la récupération des zones: $e'));
    } finally {
      isLoading.value = false;
    }
  }

  /// Get a single zone by ID from the current list
  ZoneModel? getZoneById(int id) {
    try {
      return zoneList.firstWhereOrNull((zone) => zone.id == id);
    } catch (e) {
      return null;
    }
  }
  Future<void> uploadFile(XFile file, BuildContext context) async {
    // Check if a file is already uploaded
    if (isFileUploaded.value) {
      Helper.showSnackBar('Un plan est déjà téléchargé. Veuillez supprimer le plan existant avant d\'en ajouter un nouveau.', context, SnackBarType.warning);
      return;
    }
    
    late BuildContext dialogContext;

    // Show loading dialog
    unawaited(showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        dialogContext = context;
        return AlertDialog(
          backgroundColor: Colors.white,
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SpinKitCircle(color: AppColors.primaryColor),
              const SizedBox(height: 10),
              Text(
                'Téléchargement du fichier en cours...',
                textAlign: TextAlign.center,
                style: AppTextStyles.uploadText.copyWith(color: Colors.black),
              ),
            ],
          ),
        );
      },
    ));

    try {
      final result = await Helper.uploadFile(file);
      if (result.containsKey('fileId') && result['fileId'] != 0) {
        path = result['filePath'];
        size = await Helper.getFileSizeFromXFile(file, 2);
        fileId = result['fileId']; // Store the fileId
        
        // Clear existing files and add the new one
        files.clear();
        files.add(file);
        isFileUploaded.value = true;
        
        Helper.showSnackBar('Plan téléchargé avec succès.', context, SnackBarType.success);
      } else {
        Helper.showSnackBar('Échec du téléchargement du fichier.', context, SnackBarType.error);
      }
    } catch (e) {
      Helper.showSnackBar('Erreur lors du téléchargement: $e', context, SnackBarType.error);
    } finally {
      // Use `Navigator.of(context).pop()` directly instead of dialogContext
      if (Navigator.canPop(context)) {
        Navigator.of(context).pop();
      }
    }
  }

  Future<void> downloadZoneFile(String path) async {
    try {
      // Show loading indicator

      final dio = Dio();
      final String url =
          '${BaseUrlConfig.getBaseUrl}/$path';

      // Get download directory
      Directory? downloadsDir;
      if (Platform.isAndroid) {
        // For Android, use the Downloads directory
        downloadsDir = Directory('/storage/emulated/0/Download');
        if (!await downloadsDir.exists()) {
          downloadsDir = await getExternalStorageDirectory();
        }
      } else {
        // For iOS, use the Documents directory
        downloadsDir = await getApplicationDocumentsDirectory();
      }

      if (downloadsDir == null) {
        Get.snackbar(
          'Erreur',
          'Impossible de trouver le répertoire de téléchargement',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
        return;
      }

      // Create a meaningful filename with date and subscription ID
      final String timestamp = DateFormat('yyyyMMdd_HHmmss').format(DateTime.now());
      final String fileName = 'plan_$timestamp.pdf';
      final String filePath = '${downloadsDir.path}/$fileName';

      final Options options = Options(
        headers: {
          HttpHeaders.authorizationHeader:
          'Bearer ${injector<HiveHelper>().getToken()}',
        },
        responseType: ResponseType.bytes,
      );

      final response = await dio.get(url, options: options);

      if (response.statusCode == 200) {
        // Save the file
        final file = File(filePath);
        await file.writeAsBytes(response.data);


        // Show success message with option to open the file
        Get.snackbar(
          'Succès',
          'Facture téléchargée avec succès: $fileName',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.green,
          colorText: Colors.white,
          duration: Duration(seconds: 5),

        );
      } else {
        Get.snackbar(
          'Erreur',
          'Échec du téléchargement. Code: ${response.statusCode}',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
      }
    } catch (e) {
      Get.snackbar(
        'Erreur',
        'Erreur lors du téléchargement du PDF: $e',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      print("Erreur lors du téléchargement du PDF: $e");
    }
  }
  void viewZoneFile(String path) {
    final String url =
        '${BaseUrlConfig.getBaseUrl}/$path';
    print('PDF URL: $url');
   Get.to(PDFViewer(pdfUrl: url ,));
  }

  void deleteZone(context, int id) {
    Helper.showDeleteConfirmationDialog(context, () async {
      final result = await injector<ZoneRepoImpl>().deleteZone(id);
      result.fold(
        (failure) {
          Helper.showSnackBar(failure.message, context, SnackBarType.error);
        },
        (data) {
          Helper.showSnackBar('Zone supprimée avec succès', context, SnackBarType.success);
          // Remove the deleted zone from the list

          // Refresh the zones list
          getAllZones();
        }
      );
    });
  }

  void removeUploadedFile() {
    files.clear();
    isFileUploaded.value = false;
    path = '';
    size = '';
    fileId = -1;
  }

}


