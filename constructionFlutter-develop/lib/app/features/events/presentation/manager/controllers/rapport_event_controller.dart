import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../../core/enums/enums.dart';
import '../../../../../core/helpers/helpers.dart';
import '../../../../../core/helpers/hive_helper.dart';
import '../../../../../core/services/injector.dart';
import '../../../../home/home.dart';
import '../../../../login/data/models/user.dart';
import '../../../../reserves/presentation/manager/controllers/reserve_controller.dart';
import '../../../data/models/event_model.dart';
import '../../../data/models/objection_model.dart';
import '../../../data/models/control_rapport_model.dart' as pvModel;
import '../../../data/repositories/event_repo.dart';
import 'event_controller.dart';

class RapportEventController extends GetxController with StateMixin<List<pvModel.EventRapportModel>> {
  /// Text editing controllers for PV details
  TextEditingController pvNameController = TextEditingController();
  TextEditingController pvLocationController = TextEditingController();
  TextEditingController objectionController = TextEditingController();
  TextEditingController pvCommentController = TextEditingController();
  /// Form keys for each step in the project creation process
  final GlobalKey<FormState> step1FormKey = GlobalKey<FormState>();

  /// Loading
  RxBool isLoading = false.obs;
  final List<pvModel.EventRapportModel> pvList = <pvModel.EventRapportModel>[];

  /// old Version
  /*** final titleController = TextEditingController();
      final descriptionControllers = <TextEditingController>[].obs;
      final activityControllers = <ActivityCard>[].obs;
      final reserveControllers = <TextEditingController>[].obs; */ //

  ActivityElement? activityElement = ActivityElement(activity: null, tasks: [], statusCounts: null);
  List<User?>? usersList = [];

  RxList<Map<String, dynamic>> taskDataList = <Map<String, dynamic>>[].obs;
  RxList<Map<String, dynamic>> usersDataList = <Map<String, dynamic>>[].obs;

  // Method to populate taskDataList based on activityElement
  void populateTaskDataList() {
    taskDataList.clear(); // Clear existing data to avoid duplication
    activityElement?.tasks.forEach((task) {
      task.taskControls.forEach((control) {
        taskDataList.add({
          'id': control.idTaskControlStatus,
          'status': control.status,
          'preuvePath': control.evidencePath,
          'description': control.descriptionTaskControl,
        });
      });
    });
  }

  void populateUserDataList() {
    usersDataList.clear(); // Clear existing data to avoid duplication
    usersList?.forEach((user) {
      usersDataList.add({
        'id': user?.id ?? 0, // Fallback to 0 if user.id is null
        'status': user?.id == injector<HiveHelper>().getUser()?.id ? 'present' : 'absent', // Default status
      });
    });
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
  void updateTaskStatus(int? taskId, String status) {
    final task = taskDataList.firstWhere(
      (task) => task['id'] == taskId,
      orElse: () => {},
    );
    if (task != null) {
      task['status'] = status;
      taskDataList.refresh(); // Notify reactive updates
    }
  }

  // Method to update task preuve (proof)
  void updateTaskPreuve(int? taskId, String preuve) {
    final task = taskDataList.firstWhere((task) => task['id'] == taskId, orElse: () => {});
    if (task != null) {
      task['preuvePath'] = preuve;
      update(); // Notify listeners
    }
  }

  String? getStatusById(int? taskId) {
    final task = taskDataList.firstWhere(
      (task) => task['id'] == taskId,
      orElse: () => {}, // Return null if task is not found
    );
    if (task != null) {
      return task['status']; // Return the status if task is found
    } else {
      // Handle case where task is not found
      print('Task with ID $taskId not found!');
      return null; // Return null or any default value
    }
  }

  // Method to update task description
  void updateTaskDescription(int? taskId, String description) {
    var task = taskDataList.firstWhere((task) => task['id'] == taskId, orElse: () => {});
    if (task != null) {
      task['description'] = description;
      update(); // Notify listeners
    }
  }

  Future<void> uploadPreuveTaskControl(BuildContext context, int? taskControlId) async {
    final XFile? selectedImage = await Helper.getImageFromGallery();

    if (selectedImage == null) {
      Helper.showSnackBar('Aucune image sélectionnée.', context, SnackBarType.error);
      return;
    }
    try {
      final result = await Helper.uploadFile(selectedImage);
      final String filePath = result['filePath'];

      updateTaskPreuve(taskControlId, filePath ?? '');
    } catch (e) {
      Helper.showSnackBar('Erreur lors de l\'upload de l\'image: ${e.toString()}', context, SnackBarType.error);
    } finally {}
  }

  Future<void> getAllPvByEventId() async {

    pvList.clear();
    change([], status: RxStatus.loading());
    final result = await injector<EventRepoImpl>().getAllEventRapportByEventId(Get.find<EventController>().idEvent ?? -1);
    result.fold(
      (failure) {
        change([], status: RxStatus.error(failure.message));
      },
      (pvModels) {
        if (pvModels?.isEmpty ?? true) {
          change([], status: RxStatus.empty());
        } else {
          pvList.assignAll(pvModels!); // Assign fetched projects to the projectList
          change(pvList, status: RxStatus.success());
        }
      },
    );
  }

  ///ADD Pv
  Future<void> addEventRapport({required BuildContext context }) async {
    isLoading.toggle();
    try {
      final result = await injector<EventRepoImpl>().addEventRapport(
        pvModel.EventRapportModel(
          nom: pvNameController.text,
          zone: pvLocationController.text,
          comment : '',
          eventId: Get.find<EventController>().idEvent,
            projectId: Get.find<HomeController>().selectedIdProject,
          parcourir: taskDataList,
          userStatut : usersDataList

        ),
      );

      await result.fold(
        (l) {
          Helper.showSnackBar(l.message, context, SnackBarType.error);
        },
        (r) async {
          // Clear all fields
          clearFields();
          
          // Refresh event data
          final eventController = Get.find<EventController>();
          if (eventController.idEvent != null) {
            // Refresh the current event details
            await eventController.getEventById(eventController.idEvent!, context);
          }
          
          // Refresh PV list
          await getAllPvByEventId();
          
          Get.back();
          Helper.showSnackBar('Votre PV a été créé avec succès', context, SnackBarType.success);
        },
      );
    } catch (e) {
      Get.snackbar('Error', 'Erreur lors de la création du PV: $e');
    } finally {
      isLoading.toggle();
    }
  }
  Future<void> approvedPv({required BuildContext context,required int pvId}) async {
    isLoading.toggle();
    try {
     final currentUser = injector<HiveHelper>().getUser(); // Fetch the current user from Hive

      final result = await injector<EventRepoImpl>().approvedPv(
        currentUser?.id ?? -1,   pvId,
      );

      await result.fold(
        (l) {
          Helper.showSnackBar(l.message, context, SnackBarType.error);
        },
        (r) async {
          Get.back();
          Helper.showSnackBar('Votre réserve a été crée avec succès', context, SnackBarType.success);
        },
      );
    } catch (e) {
      Get.snackbar('Error', 'Error during logging in: $e');
    } finally {
      isLoading.toggle();
    }
  }

  Future<void> addObjection({required BuildContext context , required int pvId}) async {
    isLoading.toggle();
    try {
      if (objectionController.text.trim().isEmpty) {
        Helper.showSnackBar('Veuillez saisir une objection', context, SnackBarType.warning);
        isLoading.toggle();
        return;
      }
      
      final result = await injector<EventRepoImpl>().addObjection(
        ObjectionModel(
          objection: objectionController.text,
          userId: injector<HiveHelper>().getUser()?.id,
          pvId: pvId,
        ),
      );

      await result.fold(
        (l) {
          Helper.showSnackBar(l.message, context, SnackBarType.error);
        },
        (r) async {
          objectionController.clear(); // Clear the objection text field after submission
          Helper.showSnackBar('Votre objection a été ajoutée avec succès', context, SnackBarType.success);
          
          // Refresh PV data to update objections list
          await refreshPvDetails(pvId);
        },
      );
    } catch (e) {
      Get.snackbar('Error', 'Erreur lors de l\'ajout de l\'objection: $e');
    } finally {
      isLoading.toggle();
    }
  }

  // Method to refresh PV details after adding an objection
  Future<void> refreshPvDetails(int pvId) async {
    try {
      final result = await injector<EventRepoImpl>().getPvById(pvId);
      
      result.fold(
        (failure) {
          print('Failed to refresh PV details: ${failure.message}');
        },
        (updatedPv) {
          if (updatedPv != null) {
            // Find and update the PV in the list
            final index = pvList.indexWhere((pv) => pv.id == pvId);
            if (index != -1) {
              pvList[index] = updatedPv;
              change(pvList, status: RxStatus.success());
            }
            
            // If we're on the details screen, update the arguments
            if (Get.arguments != null && Get.arguments['pvModel'] != null) {
              if (Get.arguments['pvModel'].id == pvId) {
                Get.arguments['pvModel'] = updatedPv;
                update(); // Notify UI to rebuild
              }
            }
          }
        },
      );
    } catch (e) {
      print('Error refreshing PV details: $e');
    }
  }
  
  /// Clear all form fields and reset data
  void clearFields() {
    // Clear text controllers
    pvNameController.clear();
    pvLocationController.clear();
    objectionController.clear();
    
    // Reset task data
    taskDataList.clear();
    
    // Reset user data while preserving the structure
    for (var user in usersDataList) {
      // Reset user status to default (absent)
      user['status'] = 'absent';
      // If the user is the current user, mark them as present
      if (user['id'] == injector<HiveHelper>().getUser()?.id) {
        user['status'] = 'present';
      }
    }
    
    // Notify listeners about the changes
    usersDataList.refresh();
    taskDataList.refresh();
    update();
  }
}
