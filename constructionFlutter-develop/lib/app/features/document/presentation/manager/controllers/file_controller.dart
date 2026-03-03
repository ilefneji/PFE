import 'dart:async';
import 'dart:io';

import 'package:constructionflutter/app/core/helpers/helpers.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as p;

import '../../../../../config/config.dart';
import '../../../../../core/enums/enums.dart';
import '../../../../../core/services/injector.dart';
import '../../../../../core/widgets/pdf_view_widget.dart';
import '../../../../home/presentation/manager/controllers/home_controller.dart';
import '../../../../zone/data/models/zone_model.dart';
import '../../../../zone/data/repositories/zone_repo.dart';
import '../../../data/models/file_model.dart';
import '../../../data/repositories/document_repo.dart';
import 'folder_controller.dart';

class FileController extends GetxController with StateMixin<List<FileModel>> {
  final RxList<FileModel> filesList = <FileModel>[].obs;
  final RxBool isLoading = false.obs;

  String path = '';
  String size = '';

  // Form key for the first step
  final GlobalKey<FormState> step1FormKey = GlobalKey<FormState>();

  // Text controller for the file name
  final TextEditingController fileNameController = TextEditingController();

  @override
  Future<void> onInit() async {
    super.onInit();
    //await fetchFiles();
  }

  /// Fetch files by folder ID and update the state
  /*** Future<void> fetchFiles() async {
      filesList.clear();
      change([], status: RxStatus.loading());

      final folderId = Get.find<FolderController>().idFolder;
      final result = await injector<DocumentRepoImpl>().getAllFilesByFolderId(folderId);

      result.fold(
      (failure) => change([], status: RxStatus.error(failure.message)),
      (files) {
      if (files?.isEmpty ?? true) {
      change([], status: RxStatus.empty());
      } else {
      filesList.assignAll(files!);
      change(filesList, status: RxStatus.success());
      }
      },
      );
      }
   **/

  /// Add a new file
  Future<void> addFile({required BuildContext context}) async {
    if (fileNameController.text.trim().isEmpty || path.isEmpty) {
      Helper.showSnackBar('Veuillez remplir tous les champs obligatoires.', context, SnackBarType.error);
      return;
    }

    isLoading.toggle();
    try {
      final folderId = Get.find<FolderController>().idFolder;
      final file = FileModel(
        folderId: folderId,
        name: fileNameController.text,
        path: path,
        size: size,
      );

      final result = await injector<DocumentRepoImpl>().addFile(file);

      result.fold(
        (failure) => Helper.showSnackBar(failure.message, context, SnackBarType.error),
        (_) async {
          clearData();
          //await fetchFiles();
          await Get.find<FolderController>().getTreeByProjectId();
          Helper.showSnackBar('Votre document a été créé avec succès.', context, SnackBarType.success);
          Get.back();
        },
      );
    } catch (e) {
      Helper.showSnackBar('Erreur lors de l’ajout du fichier: $e', context, SnackBarType.error);
    } finally {
      isLoading.toggle();
    }
  }

  /// Upload a file and handle dialog visibility
  Future<void> uploadFile(XFile file, BuildContext context) async {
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
        Helper.showSnackBar('Fichier téléchargé avec succès.', context, SnackBarType.success);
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

  /// Clear form data
  void clearData() {
    fileNameController.clear();
    path = '';
  }

  Future<void> deleteFile(int? idFolder, BuildContext context) async {
    if (idFolder == null) {
      Helper.showNotification('Invalid folder ID');
      return;
    }

    final result = await injector<DocumentRepoImpl>().deleteFile(idFolder);
    result.fold(
      (failure) {
        Helper.showSnackBar(
          failure.message,
          context,
          SnackBarType.error,
        );
      },
      (success) {
        Get.find<FolderController>().getTreeByProjectId();
        Get.find<FolderController>().shouldRebuild.value = true;
        update();
        Helper.showSnackBar('Supprimé avec succès', context, SnackBarType.success);
      },
    );
  }

  Future<void> updateFile(int id, String newName, BuildContext context) async {
    isLoading.toggle();

    try {
      final result = await injector<DocumentRepoImpl>().updateFile(
        id,
        newName,
      );

      await result.fold(
        (failure) {
          Helper.showSnackBar(
            failure.message,
            context,
            SnackBarType.error,
          );
        },
        (response) async {
          if (response != null) {
            await Get.find<FolderController>().getTreeByProjectId();
            Get.find<FolderController>().shouldRebuild.value = true;
            Helper.showSnackBar(
              'Votre dossier a été mis à jour avec succès.',
              context,
              SnackBarType.success,
            );
          }
        },
      );
    } catch (error) {
      Get.snackbar('Erreur', 'Une erreur est survenue : $error');
    } finally {
      isLoading.toggle();
    }
  }
  Future<void> openOrDownloadPdf(String? filePath, String fileName, BuildContext context) async {
    if (filePath == null) {
      Get.snackbar('Error', 'Invalid file path');
      return;
    }

    try {
      final pdfExtension = p.extension(filePath).replaceFirst('.', '').toLowerCase();
      final isPdf = pdfExtension == 'pdf';

      if (isPdf) {
        // Open the PDF if a viewer is available
        await Get.to(() => PDFViewer(
          pdfUrl: '${BaseUrlConfig.getBaseUrl}/$filePath',
        ));
      } else {
        // Download the PDF if no viewer is available
        await downloadFile('${BaseUrlConfig.getBaseUrl}/$filePath', '$fileName.$pdfExtension', context);
      }
    } catch (error) {
      Get.snackbar('Error', 'An error occurred while handling the PDF: $error');
    }
  }

  Future<void> downloadFile(String fileUrl, String fileName, BuildContext context) async {
    try {
      final Uri uri = Uri.parse(fileUrl);

      // Fetch the file
      final response = await http.get(uri);

      if (response.statusCode == 200) {
        // Ask the user to pick a location
        final result = await FilePicker.platform.getDirectoryPath();
        if (result == null) {
          // If the user cancels the file picker, exit the function
          return;
        }

        final selectedDirectory = Directory(result);
        final filePath = '${selectedDirectory.path}/$fileName';

        // Ensure the directory exists
        if (!(await selectedDirectory.exists())) {
          await selectedDirectory.create(recursive: true);
        }

        // Write the file to the selected directory
        final file = File(filePath);
        await file.writeAsBytes(response.bodyBytes);

        // Notify the user
        Helper.showSnackBar('Fichier téléchargé avec succès : $filePath', context, SnackBarType.success);
      } else {
        Get.snackbar('Error', 'Failed to download the file');
      }
    } catch (error) {
      Get.snackbar('Error', 'An error occurred during download: $error');
    }
  }
  void viewFile(String path) {
    final String url =
        '${BaseUrlConfig.getBaseUrl}/$path';
    print('PDF URL: $url');
    Get.to(PDFViewer(pdfUrl: url ,));
  }
  Future<void> transfertToPlan({required BuildContext context,required String name,required int fileId}) async {
    isLoading.toggle();

    try {

      final result = await injector<ZoneRepoImpl>().addZone(
          ZoneModel(
            name:  name,
            description: name,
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
        },
      );
    } catch (e) {
      Get.snackbar('Error', 'Error during logging in: $e');
    } finally {
      isLoading.toggle(); // This will stop the loading spinner
    }

  }

}
