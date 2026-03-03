import 'dart:io';
import 'dart:async';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../../../../config/app_colors.dart';
import '../../../../../config/base_url_config.dart';
import '../../../../../core/enums/enums.dart';
import '../../../../../core/helpers/helpers.dart';
import '../../../../../core/helpers/hive_helper.dart';
import '../../../../../core/services/injector.dart';
import '../../../../home/home.dart';
import '../../../../login/data/models/user.dart';
import '../../../../reserves/presentation/manager/controllers/reserve_controller.dart';
import '../../../data/models/event_model.dart';
import '../../../data/models/objection_model.dart';
import '../../../data/models/pv_model.dart';
import '../../../data/repositories/event_repo.dart';
import 'event_controller.dart';
import 'package:http/http.dart' as http;

class PVController extends GetxController with StateMixin<List<PvModel>> {
  /// Text editing controllers for PV details
  TextEditingController pvNameController = TextEditingController();
  TextEditingController pvLocationController = TextEditingController();
  TextEditingController objectionController = TextEditingController();

  // File attachments for main comment
  RxList<XFile> pvCommentFiles = <XFile>[].obs;

  RxList<Map<String, dynamic>> usersDataList = <Map<String, dynamic>>[].obs;
  List<User?>? usersList = [];

  // List to store multiple comment controllers
  RxList<TextEditingController> commentControllers =
      <TextEditingController>[].obs;
  RxList<Map<String, dynamic>> listCommentIds = <Map<String, dynamic>>[].obs;

  int indexOfCommentController = 0;

  // List to store file attachments for each additional comment
  RxList<RxList<XFile>> commentFilesLists = <RxList<XFile>>[].obs;

  /// Form keys for each step in the project creation process
  final GlobalKey<FormState> step1FormKey = GlobalKey<FormState>();

  /// Loading
  RxBool isLoading = false.obs;
  final List<PvModel> pvList = <PvModel>[];

  // Method to add a new comment controller
  void addCommentController() {
    indexOfCommentController++;
    commentControllers.add(TextEditingController());
    commentFilesLists.add(<XFile>[].obs);
  }

  // Method to add a comment with an associated image ID
  void addCommentWithImage(String commentText, int imageId,
      {int? commentIndex}) {
    // If commentIndex is not provided, use the current index
    final index = commentIndex ?? indexOfCommentController;

    // If we need a new controller, add one
    if (index >= commentControllers.length) {
      addCommentController();
    }

    // Set the comment text
    commentControllers[index].text = commentText;

    // Associate the image ID with this comment
    _addImageToComment(index, imageId);
  }

  // Helper method to associate an image ID with a comment
  void _addImageToComment(int commentIndex, int imageId) {
    final existingIndex =
        listCommentIds.indexWhere((item) => item['commentId'] == commentIndex);

    if (existingIndex >= 0) {
      // Add to existing images array
      if (listCommentIds[existingIndex]['images'] == null) {
        listCommentIds[existingIndex]['images'] = <int>[imageId];
      } else {
        final List<dynamic> images =
            listCommentIds[existingIndex]['images'] as List<dynamic>;
        images.add(imageId);
      }
    } else {
      // Create new entry
      listCommentIds.add({
        'commentId': commentIndex,
        'images': <int>[imageId]
      });
    }

    // Refresh the list to update UI
    listCommentIds.refresh();
  }

  // Example method to add a specific comment with image ID 2
  void addExampleComment() {
    // This adds a comment with text "tkdfj" and associates it with image ID 2
    addCommentWithImage("tkdfj", 2);
  }

  // Method to add a file to the main comment
  void addFileToPvComment(XFile file) {
    pvCommentFiles.add(file);
  }

  Future<void> uploadPreuvePv(
      BuildContext context, int? taskControlId, XFile selectedFile,
      {int? commentIndex}) async {
    if (selectedFile == null) {
      Helper.showSnackBar(
          'Aucune image sélectionnée.', context, SnackBarType.error);
      return;
    }
    try {
      isLoading.value = true;
      final result = await Helper.uploadFile(selectedFile);
      final int fileId = result['fileId'] ?? '';

      if (fileId != 0) {
        // Convert fileId to int if possible
        try {
          // If commentIndex is provided, associate the image with that comment
          if (commentIndex != null) {
            // Add file to the comment's file list for UI display if needed
            if (commentIndex < commentFilesLists.length) {
              addFileToComment(selectedFile, commentIndex);
            }

            // Associate the image ID with this comment using the helper method
            _addImageToComment(commentIndex, fileId);

            Helper.showSnackBar('Image associée au commentaire avec succès',
                context, SnackBarType.success);
          } else if (taskControlId != null) {
            // Handle the task control case if needed
            // updateTaskPreuve(taskControlId, fileIdStr);
            Helper.showSnackBar('Image associée à la tâche avec succès',
                context, SnackBarType.success);
          }
        } catch (e) {
          // If fileId is not a valid integer
          Helper.showSnackBar(
              'Format d\'ID invalide: $fileId', context, SnackBarType.error);
        }
      }
    } catch (e) {
      print(e);
      Helper.showSnackBar(
          'Erreur lors de l\'upload de l\'image: ${e.toString()}',
          context,
          SnackBarType.error);
    } finally {
      isLoading.value = false;
    }
  }

  // Method to add a file to a specific comment
  void addFileToComment(XFile file, int index) {
    if (index >= 0 && index < commentFilesLists.length) {
      commentFilesLists[index].add(file);
    }
  }

  void populateUserDataList() {
    usersDataList.clear(); // Clear existing data to avoid duplication
    usersList?.forEach((user) {
      usersDataList.add({
        'id': user?.id ?? 0, // Fallback to 0 if user.id is null
        'status': user?.id == injector<HiveHelper>().getUser()?.id
            ? 'present'
            : 'absent', // Default status
      });
    });
  }

  Future<void> addPv({required BuildContext context}) async {
    isLoading.toggle();
    try {
      // Get current user and event ID
      final currentUser = injector<HiveHelper>().getUser();
      final eventController = Get.find<EventController>();

      // Create comments list
      final List<CommentModel> comments = [];

      // Add comments from all comment controllers
      for (int i = 0; i < commentControllers.length; i++) {
        final controller = commentControllers[i];
        if (controller.text.isNotEmpty) {
          // Find if this comment has associated images
          final commentData = listCommentIds.firstWhere(
            (item) => item['commentId'] == i,
            orElse: () => <String, dynamic>{'commentId': i, 'images': null},
          );

          // Get the first image ID if available
          int? fileId;
          if (commentData['images'] != null &&
              (commentData['images'] as List).isNotEmpty) {
            // Get the first image ID from the list
            final firstImage = (commentData['images'] as List).first;
            // Make sure it's an integer
            if (firstImage is int) {
              fileId = firstImage;
            }
          }

          // Create the comment model with the fileId
          comments.add(CommentModel(
            content: controller.text,
            userId: currentUser?.id,
            fileId: fileId,
          ));
        }
      }

      final result = await injector<EventRepoImpl>().addPv(PvModel(
        nom: pvNameController.text,
        zone: pvLocationController.text,
        userId: currentUser?.id,
        eventId: eventController.idEvent,
        comments: comments.isEmpty ? null : comments,
        userStatut: usersDataList,
      ));

      await result.fold(
        (l) {
          Helper.showSnackBar(l.message, context, SnackBarType.error);
        },
        (r) async {
          // Clear all fields
          clearFields();

          // Refresh event data

          // Refresh PV list and update UI
          await getAllPvByEventId();
          Get.back();
await eventController.getAllActivityByProject(Get.find<HomeController>().selectedIdProject!);
          // Update the selected tab in EventController
          // Ensure UI updates
          // First navigate back to the previous screen
          Helper.showSnackBar(
              'Votre PV a été créé avec succès', context, SnackBarType.success);
          Future.delayed(const Duration(seconds: 2), () {
            eventController.selectedItem.value = 2;
            eventController.update();
          });
        },
      );
    } catch (e) {
      Get.snackbar('Error', 'Erreur lors de la création du PV: $e');
    } finally {
      // Ensure fields are cleared after attempting to create a PV
      clearFields();
      isLoading.toggle();
    }
  }

  void updateUserStatus(int userId, bool isSelected) {
    // Find the user by ID in the usersDataList
    final userIndex = usersDataList.indexWhere((user) => user['id'] == userId);
    if (userIndex != -1) {
      // Update the status based on the selection state
      usersDataList[userIndex]['status'] = isSelected ? 'present' : 'absent';
      usersDataList.refresh(); // Notify listeners about the change
    }
  }

  Future<void> getAllPvByEventId() async {
    pvList.clear();
    change([], status: RxStatus.loading());
    final result = await injector<EventRepoImpl>()
        .getAllPvByEventId(Get.find<EventController>().idEvent ?? -1);
    result.fold(
      (failure) {
        change([], status: RxStatus.error(failure.message));
      },
      (pvModels) {
        if (pvModels?.isEmpty ?? true) {
          change([], status: RxStatus.empty());
        } else {
          pvList.assignAll(
              pvModels!); // Assign fetched projects to the projectList
          change(pvList, status: RxStatus.success());
        }
      },
    );
  }

  ///ADD Pv

  /// Clear all form fields and reset data
  void clearFields() {
    // Clear text controllers
    pvNameController.clear();
    pvLocationController.clear();
    objectionController.clear();

    // Clear all comment controllers and remove them
    for (var controller in commentControllers) {
      controller.dispose();
    }
    commentControllers.clear();
    indexOfCommentController = 0;

    // Clear file attachments
    pvCommentFiles.clear();
    for (var filesList in commentFilesLists) {
      filesList.clear();
    }
    commentFilesLists.clear();

    // Clear comment-image associations
    listCommentIds.clear();

    // Reset participant statuses to defaults
    usersDataList.clear();
    populateUserDataList();

    update();
  }

  /// Request storage permissions with proper user feedback
  Future<bool> _requestStoragePermission(BuildContext context) async {
    // For Android 13+ (API level 33+), we need to request specific permissions
    // For Android 12 and below, we can use the storage permission
    List<Permission> permissions = [];
    
    // Add the appropriate permissions based on Android version
    permissions.add(Permission.storage);
    
    // On Android 13+, we also need photos and media permissions
    if (Platform.isAndroid) {
      permissions.add(Permission.photos);
      permissions.add(Permission.videos);
      permissions.add(Permission.audio);
    }
    
    // Check if all permissions are already granted
    bool allGranted = true;
    for (var permission in permissions) {
      final status = await permission.status;
      if (!status.isGranted) {
        allGranted = false;
        break;
      }
    }
    
    if (allGranted) {
      return true;
    }
    
    // Show custom dialog explaining why we need permission
    bool shouldRequest = await showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) => Dialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          elevation: 0,
          backgroundColor: Colors.transparent,
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Icon at the top
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.primaryColor.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.folder_open,
                    color: AppColors.primaryColor,
                    size: 40,
                  ),
                ),
                const SizedBox(height: 16),
                // Title
                Text(
                  'Permission de stockage requise',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppColors.grey800,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 12),
                // Content
                Text(
                  'Pour télécharger les fichiers, l\'application a besoin d\'accéder au stockage de votre appareil.',
                  style: TextStyle(
                    fontSize: 14,
                    color: AppColors.grey700,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                // Buttons
                Row(
                  children: [
                    Expanded(
                      child: TextButton(
                        style: TextButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                            side: BorderSide(color: AppColors.grey300),
                          ),
                        ),
                        child: Text(
                          'Annuler',
                          style: TextStyle(color: AppColors.grey700),
                        ),
                        onPressed: () => Navigator.of(context).pop(false),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          backgroundColor: AppColors.primaryColor,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        child: const Text('Autoriser'),
                        onPressed: () => Navigator.of(context).pop(true),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
    ) ?? false;
    
    if (!shouldRequest) {
      return false;
    }
    
    // Request all required permissions
    Map<Permission, PermissionStatus> statuses = await permissions.request();
    
    // Check if any permission was denied
    bool anyDenied = false;
    for (var entry in statuses.entries) {
      if (!entry.value.isGranted) {
        anyDenied = true;
        break;
      }
    }
    
    if (anyDenied) {
      // If permission denied, show settings dialog with the same style
      bool openSettings = await showDialog(
        context: context,
        barrierDismissible: false,
        builder: (BuildContext context) {
          return Dialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            elevation: 0,
            backgroundColor: Colors.transparent,
            child: Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Icon at the top
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.lightRed.withOpacity(0.2),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.settings,
                      color: AppColors.mediumRed,
                      size: 40,
                    ),
                  ),
                  const SizedBox(height: 16),
                  // Title
                  Text(
                    'Permission refusée',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: AppColors.grey800,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 12),
                  // Content
                  Text(
                    'Sans cette permission, vous ne pourrez pas télécharger les fichiers. Voulez-vous ouvrir les paramètres pour accorder manuellement la permission?',
                    style: TextStyle(
                      fontSize: 14,
                      color: AppColors.grey700,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 24),
                  // Buttons
                  Row(
                    children: [
                      Expanded(
                        child: TextButton(
                          style: TextButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                              side: BorderSide(color: AppColors.grey300),
                            ),
                          ),
                          child: Text(
                            'Non',
                            style: TextStyle(color: AppColors.grey700),
                          ),
                          onPressed: () => Navigator.of(context).pop(false),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            backgroundColor: AppColors.primaryColor,
                            foregroundColor: Colors.white,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          child: const Text('Ouvrir les paramètres'),
                          onPressed: () => Navigator.of(context).pop(true),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ) ?? false;
      
      if (openSettings) {
        await openAppSettings();
        // Check if all permissions are granted after settings opened
        bool allGranted = true;
        for (var permission in permissions) {
          final status = await permission.status;
          if (!status.isGranted) {
            allGranted = false;
            break;
          }
        }
        return allGranted;
      }
      return false;
    }
    
    return true;
  }

  /// Show a beautiful success dialog when download is complete
  void _showDownloadSuccessDialog(BuildContext context, String filePath) {
    // Extract filename from path
    final fileName = filePath.split('/').last;
    
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return Dialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          elevation: 0,
          backgroundColor: Colors.transparent,
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Success icon
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.baseGreen.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.check_circle,
                    color: AppColors.baseGreen,
                    size: 40,
                  ),
                ),
                const SizedBox(height: 16),
                // Title
                Text(
                  'Téléchargement réussi',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppColors.grey800,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 12),
                // Content
                Text(
                  'Le fichier a été téléchargé avec succès:',
                  style: TextStyle(
                    fontSize: 14,
                    color: AppColors.grey700,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                // Filename with background
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    color: AppColors.grey100,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: AppColors.grey200),
                  ),
                  child: Text(
                    fileName,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: AppColors.grey800,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(height: 24),
                // Button
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      backgroundColor: AppColors.primaryColor,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: const Text('OK'),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> downloadComment(String fileUrl, BuildContext context) async {
    try {
      // Request storage permission with proper UI
      bool hasPermission = await _requestStoragePermission(context);
      if (!hasPermission) {
        Helper.showSnackBar(
            'Permission de stockage requise pour télécharger le fichier', 
            context, 
            SnackBarType.error);
        return;
      }
      
      // Show loading indicator
      Helper.showSnackBar(
          'Téléchargement en cours...', 
          context, 
          SnackBarType.info);
      
      final Uri uri = Uri.parse('${BaseUrlConfig.getBaseUrl}/$fileUrl');
      final String fileName = uri.pathSegments.last;

      // Fetch the file
      final response = await http.get(uri);

      if (response.statusCode == 200) {
        String? filePath;
        
        try {
          // Try to use the Downloads directory first
          final directory = await getExternalStorageDirectory();
          if (directory != null) {
            // Create a subdirectory for our app
            final appDir = Directory('${directory.path}/ZetaBox');
            if (!(await appDir.exists())) {
              await appDir.create(recursive: true);
            }
            filePath = '${appDir.path}/$fileName';
          } else {
            // Fallback to app documents directory
            final appDocDir = await getApplicationDocumentsDirectory();
            final appDir = Directory('${appDocDir.path}/ZetaBox');
            if (!(await appDir.exists())) {
              await appDir.create(recursive: true);
            }
            filePath = '${appDir.path}/$fileName';
          }
          
          // Write the file
          final file = File(filePath);
          await file.writeAsBytes(response.bodyBytes);
          
          // Show success dialog
          _showDownloadSuccessDialog(context, filePath);
          
          // Also show a snackbar for immediate feedback
          Helper.showSnackBar(
              'Fichier téléchargé avec succès dans ZetaBox', 
              context, 
              SnackBarType.success);
              
        } catch (innerError) {
          print('Inner error: $innerError');
          
          // If the above approach fails, try using FilePicker as a fallback
          final result = await FilePicker.platform.getDirectoryPath();
          if (result == null) {
            // User canceled
            Helper.showSnackBar(
                'Téléchargement annulé', 
                context, 
                SnackBarType.warning);
            return;
          }
          
          final selectedDirectory = Directory(result);
          filePath = '${selectedDirectory.path}/$fileName';
          
          // Write the file
          final file = File(filePath);
          await file.writeAsBytes(response.bodyBytes);
          
          // Show success dialog
          _showDownloadSuccessDialog(context, filePath);
          
          // Also show a snackbar for immediate feedback
          Helper.showSnackBar(
              'Fichier téléchargé avec succès', 
              context, 
              SnackBarType.success);
        }
      } else {
        Helper.showSnackBar(
            'Échec du téléchargement: ${response.statusCode}', 
            context, 
            SnackBarType.error);
      }
    } catch (error) {
      print('Download error: $error');
      Helper.showSnackBar(
          'Erreur lors du téléchargement: ${error.toString()}', 
          context, 
          SnackBarType.error);
    }
  }

}
