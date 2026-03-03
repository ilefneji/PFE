import 'package:constructionflutter/app/core/helpers/helpers.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:path/path.dart' as p;

import '../../../../../core/core.dart';
import '../../../../home/home.dart';
import '../../../data/models/document_model.dart';
import '../../../data/models/folder_model.dart';
import '../../../data/repositories/document_repo.dart';

class FolderController extends GetxController
    with StateMixin<List<DocumentModel>> {
  final RxList<DocumentModel> documentList = <DocumentModel>[].obs;
  final RxBool shouldRebuild = false.obs; // Add RxBool field

  RxBool isLoading = false.obs;
  int? idFolder;
  bool fileSelectionMode = false;
  String nameFolder = '';

  /// Form keys for each step in the project creation process
  final GlobalKey<FormState> step1FormKey = GlobalKey<FormState>();

  /// Text editing controllers for project details
  TextEditingController folderNameController = TextEditingController();

  @override
  Future<void> onInit() async {
    super.onInit();
    await getTreeByProjectId();
  }

  Future<void> addFolder({required BuildContext context}) async {
    isLoading.toggle();
    try {
      final result = await injector<DocumentRepoImpl>().addFolder(FolderModel(
        projectId: Get.find<HomeController>().projectModel.id,
        name: folderNameController.text,
        parentId: idFolder,
      ));
      await result.fold(
        (l) {
          Helper.showSnackBar(l.message, context, SnackBarType.error);
        },
        (r) async {
          clearData();
          await getTreeByProjectId();
          Helper.showSnackBar('Votre Dossier a été crée avec succés', context,
              SnackBarType.success);
          Get.back();
        },
      );
    } catch (e) {
      Get.snackbar('Error', 'Error during logging in: $e');
    } finally {
      isLoading.toggle(); // This will stop the loading spinner
    }
  }

  FolderModel? findFolderById(int? id) {
    // Recursive function to search in a list of subfolders
    FolderModel? searchInTree(List<FolderModel> subfolders) {
      for (var subfolder in subfolders) {
        if (subfolder.id == id) {
          return subfolder;
        }

        // Recursively search in nested subfolders
        var found = searchInTree(subfolder?.subfolders ?? []);
        if (found != null) {
          return found;
        }
      }
      return null;
    }

    // Start the search from the top-level document list
    for (var document in documentList) {
      var found = searchInTree(document.subfolders);
      if (found != null) {
        return found;
      }
    }
    for (var document in documentList) {
      if (document.id == id) {
        return FolderModel(
          id: document.id,
          name: document.name,
          createdAt: document.createdAt,
          updatedAt: document.updatedAt,
          subfolders: document.subfolders,
          files: document.files,
          count: Count(
              files: document.fileCount, children: document.subfolderCount),
        );
      }
    }
    return null;
  }

  Future<void> getTreeByProjectId() async {
    documentList.clear();
    change([], status: RxStatus.loading());
    final result = await injector<DocumentRepoImpl>()
        .getTreeByProjectId(Get.find<HomeController>().projectModel.id ?? -1);
    result.fold(
      (failure) {
        change([], status: RxStatus.error(failure.message));
      },
      (folders) {
        if (folders?.isEmpty ?? true) {
          change([], status: RxStatus.empty());
        } else {
          documentList.assignAll(
              folders!); // Assign fetched projects to the projectList
          change(documentList, status: RxStatus.success());
        }
      },
    );
  }

  void clearData() {
    folderNameController.clear();
  }

  Icon getIconFromPath(String filePath) {
    // Extract the file extension
    final extension = p.extension(filePath).replaceFirst('.', '').toLowerCase();

    // Map extension to icon
    switch (extension) {
      case 'pdf':
        return const Icon(Icons.picture_as_pdf, color: Colors.red);
      case 'doc':
      case 'docx':
        return const Icon(Icons.description, color: Colors.blue);
      case 'xls':
      case 'xlsx':
        return const Icon(Icons.table_chart, color: Colors.green);
      case 'jpg':
      case 'jpeg':
      case 'png':
      case 'gif':
        return const Icon(Icons.image, color: Colors.orange);
      case 'txt':
        return const Icon(Icons.text_snippet, color: Colors.grey);
      case 'zip':
      case 'rar':
      case '7z':
        return const Icon(Icons.folder_zip, color: Colors.brown);
      case 'mp4':
      case 'avi':
      case 'mkv':
        return const Icon(Icons.videocam, color: Colors.purple);
      case 'mp3':
      case 'wav':
        return const Icon(Icons.music_note, color: Colors.teal);
      default:
        return const Icon(Icons.insert_drive_file, color: Colors.black);
    }
  }

  Future<void> deleteFolder(int? idFolder, BuildContext context) async {
    if (idFolder == null) {
      Helper.showNotification('Invalid folder ID');
      return;
    }

    final result = await injector<DocumentRepoImpl>().deleteFolder(idFolder);
    result.fold(
      (failure) {
        Helper.showSnackBar(
          failure.message,
          context,
          SnackBarType.error,
        );
      },
      (success) {
        getTreeByProjectId();
        shouldRebuild.value = true;
        Helper.showSnackBar(
            'Supprimé avec succès', context, SnackBarType.success);
      },
    );
  }

  Future<void> updateFolder(
      int id, String newName, BuildContext context) async {
    isLoading.toggle();

    try {
      final result = await injector<DocumentRepoImpl>().updateFolder(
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
            await getTreeByProjectId();
            shouldRebuild.value = true;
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
}
