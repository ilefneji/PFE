import 'dart:async';

import 'package:constructionflutter/app/core/helpers/helpers.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../../core/core.dart';
import '../../../../activity/data/models/activity.dart';
import '../../../../activity/data/repositories/activity_repo.dart';
import '../../../../home/presentation/manager/controllers/home_controller.dart';
import '../../../../login/data/models/user.dart';
import '../../../data/models/event_model.dart';
import '../../../data/repositories/event_repo.dart';

class EventController extends GetxController with StateMixin<List<EventModel>> {
  RxInt selectedItem = 0.obs;

  /// Current event model for detail screen
  Rx<EventModel?> currentEventModel = Rx<EventModel?>(null);

  /// id projet
  int? idProject;

  /// id event
  int? idEvent;

  /// id event
  String? nameEvent;

  /// id lot
  String? idLot;

  /// Predefined event types with "Autre..." option
  final List<String> predefinedEventTypes = [
    'Démarrage des travaux',
    'Suivie des travaux',
    'Contrôle des travaux',
    'Autre...',
  ];

  /// Flag to track if "Autre..." is selected
  RxBool isCustomEventSelected = false.obs;

  /// Selected predefined event type
  RxString selectedEventType = ''.obs;

  /// Form keys for each step in the project creation process
  final GlobalKey<FormState> step1FormKey = GlobalKey<FormState>();
  final GlobalKey<FormState> step2FormKey = GlobalKey<FormState>();

  final List<ActivityModel> activityList = <ActivityModel>[];

  /// Text editing controllers for project details
  TextEditingController eventNameController = TextEditingController();
  TextEditingController eventDescriptionController = TextEditingController();
  TextEditingController eventLocationController = TextEditingController();
  TextEditingController eventDateController = TextEditingController();
  TextEditingController eventStartTimeController = TextEditingController();
  TextEditingController eventEndTimeController = TextEditingController();
  RxString duration = ''.obs;
  final List<EventModel> eventList = <EventModel>[];
  List<User?> listSelectUsers = <User?>[];
  List<User?> listUsers = <User?>[];
  RxList<ActivityModel?> listSelectActivities = <ActivityModel?>[].obs;

  /// Loading
  RxBool isLoading = false.obs;

  @override
  Future<void> onInit() async {
    eventLocationController.text =
        Get.find<HomeController>().projectModel.localisation ?? '';
    super.onInit();
    
    // Initialize currentEventModel with an empty model to avoid null errors
    currentEventModel.value ??= EventModel();

    // Initialize with first predefined event type
    if (predefinedEventTypes.isNotEmpty) {
      selectedEventType.value = predefinedEventTypes[0];
    }

    // Set up listener for selectedEventType changes
    ever(selectedEventType, (String type) {
      if (type == 'Autre...') {
        isCustomEventSelected.value = true;
      } else {
        isCustomEventSelected.value = false;
        // If a predefined type is selected, update the name controller
        if (type.isNotEmpty && type != 'Autre...') {
          eventNameController.text = type;
        }
      }
    });
  }

  Future<void> getAllEventsByIdProject(int id) async {
    idProject = id;
    eventList.clear();
    change([], status: RxStatus.loading());
    final result = await injector<EventRepoImpl>().getAllEventsByIdProject(id);
    result.fold(
      (failure) {
        change([], status: RxStatus.error(failure.message));
      },
      (projects) {
        if (projects?.isEmpty ?? true) {
          change([], status: RxStatus.empty());
        } else {
          eventList.assignAll(
              projects!); // Assign fetched projects to the projectList
          change(eventList, status: RxStatus.success());
        }
      },
    );
  }

  Future<void> getAllEventsByIdUser() async {
    eventList.clear();
    change([], status: RxStatus.loading());
    final result = await injector<EventRepoImpl>()
        .getAllEventsByIdUser(injector<HiveHelper>().getUser()?.id ?? 0);
    result.fold(
      (failure) {
        change([], status: RxStatus.error(failure.message));
      },
      (projects) {
        if (projects?.isEmpty ?? true) {
          change([], status: RxStatus.empty());
        } else {
          eventList.assignAll(
              projects!); // Assign fetched projects to the projectList
          change(eventList, status: RxStatus.success());
        }
      },
    );
  }

  /// Get All Activity
  Future<void> getAllActivityByProject(int id) async {
    final result =
        await injector<ActivityRepoImpl>().getAllActivityByProjectId(id);
    result.fold(
      (failure) {},
      (activities) {
        if (activities?.isEmpty ?? true) {
        } else {
          activityList.assignAll(
              activities!); // Assign fetched projects to the projectList
        }
      },
    );
  }

  /// Get All Activity
  Future<EventModel?> getEventById(int id, BuildContext context) async {
    final result = await injector<EventRepoImpl>().getEventById(id);
    return result.fold(
      (failure) {
        Helper.showSnackBar(failure.message, context, SnackBarType.error);
        return null;
      },
      (event) {
        // Store the event in the currentEventModel property
        currentEventModel.value = event;
        return event;
      },
    );
  }

  ///ADD Event
  Future<void> addEvent({required BuildContext context}) async {
    isLoading.toggle();
    if (activityList.isEmpty) {
      Helper.showSnackBar(
        "Veuillez d'abord sélectionner au moins une activité",
        context,
        SnackBarType.error,
      );
      return;
    }
    try {
      // Use either custom name or selected predefined type
      final String eventName = isCustomEventSelected.value
          ? eventNameController.text
          : selectedEventType.value;

      final result = await injector<EventRepoImpl>().addEvent(
        EventModel(
            projectId: idProject,
            userId: injector<HiveHelper>().getUser()?.id,
            description: eventDescriptionController.text,
            name: eventName,
            title: eventName,
            startHour: eventStartTimeController.text,
            endHour: eventEndTimeController.text,
            date: Helper.textToIsoFormat(eventDateController.text),
            zone: eventLocationController.text,
            eventData:
                Get.find<HomeController>().projectModel.userProjects?.map((e) => EventData(userId: e.id)).toList(),
            eventActivityData: listSelectActivities
                .map((activity) => EventActivityData(activityId: activity?.id))
                .toList()),
      );
      await result.fold(
        (l) {
          Helper.showSnackBar(l.message, context, SnackBarType.error);
        },
        (r) async {
          clearData();
          if (idProject != null) {
            await getAllEventsByIdProject(idProject!);
          }
          Get.back(result: true);
          Helper.showSnackBar('Votre événement a été créé avec succès', context,
              SnackBarType.success);
        },
      );
    } catch (e) {
      Get.snackbar('Erreur', 'Erreur lors de la création: $e');
    } finally {
      clearData();
      isLoading.toggle();
    }
  }

  void clearData() {
    eventNameController.clear();
    eventDescriptionController.clear();
    eventLocationController.clear();
    eventDateController.clear();
    eventStartTimeController.clear();
    eventEndTimeController.clear();
    listSelectUsers.clear();
    listSelectActivities.clear();
    duration.value = '';
    isCustomEventSelected.value = false;
    if (predefinedEventTypes.isNotEmpty) {
      selectedEventType.value = predefinedEventTypes[0];
    }
  }

  void calculateDuration() {
    final startTimeText = eventStartTimeController.text;
    final endTimeText = eventEndTimeController.text;
    duration.value = Helper.calculateDuration(startTimeText, endTimeText);
  }
}
