import 'dart:async';

import 'package:constructionflutter/app/core/helpers/helpers.dart';
import 'package:constructionflutter/app/features/activity/data/models/activity.dart';
import 'package:constructionflutter/app/features/reserves/presentation/manager/controllers/pdf_view_controller.dart';
import 'package:file_selector/file_selector.dart';
import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import '../../../../../config/app_colors.dart';
import '../../../../../config/app_text_styles.dart';
import '../../../../../core/core.dart';
import '../../../../home/home.dart';
import '../../../../login/data/models/user.dart';
import '../../../data/models/reserve_model.dart';
import '../../../data/repositories/reserve_repo.dart';
import '../../../domain/models/marker_model.dart';
import '../../../domain/models/task_reserve_model.dart';

class ReserveController extends GetxController
    with StateMixin<List<ReserveModel>> {
  /// index
  final RxInt selectedItem = 0.obs;
  final int reserveId = 0;
  /// Project ID
  int projectId = 0;

  /// Form keys for reserve creation
  final GlobalKey<FormState> reserveStep1FormKey = GlobalKey<FormState>();
  final GlobalKey<FormState> reserveStep2FormKey = GlobalKey<FormState>();

  /// Text editing controllers for reserve details
  TextEditingController nameController = TextEditingController();
  TextEditingController descriptionController = TextEditingController();
  TextEditingController locationController = TextEditingController();
  TextEditingController dateController = TextEditingController();
  TextEditingController startTimeController = TextEditingController();
  TextEditingController endTimeController = TextEditingController();

  RxList<TaskReserveModel> taskOptions = <TaskReserveModel>[].obs;

  // Priority options
  final List<String> priorityOptions = [
    'Urgent',
    'Élevée',
    'Moyenne',
    'Faible',
  ];
  final RxString selectedPriority = 'Moyenne'.obs;

  void setPriority(String priority) {
    selectedPriority.value = priority;
    update();
  }

  // Media and location data
  final RxList<XFile> images = <XFile>[].obs;
  Rx<String?> pdfPath = Rx<String?>(null);
  final List<int> filesId = [];
  final RxList<MarkerModel> markers = <MarkerModel>[].obs; // List of markers for the reserve
  int? selectedFileId; // ID of the selected PDF file

  RxString duration = ''.obs;
  final List<ReserveModel> reserves = <ReserveModel>[];

  MarkerModel? selectedZone;

  /// Loading state
  RxBool isLoading = false.obs;

  void addImage(XFile image) {
    images.add(image);
  }

  void removeImage(int index) {
    if (index >= 0 && index < images.length) {
      images.removeAt(index);
    }
  }

  void setPdfPath(String path) {
    pdfPath.value = path;
  }

  void clearMarkers() {
    markers.clear();
  }

  void setSelectedZone(MarkerModel zone) {
    selectedZone = zone;
    update();
  }

  void clearSelectedZone() {
    selectedZone = null;
    update();
  }

  @override
  Future<void> onInit() async {
    super.onInit();
    projectId = Get.find<HomeController>().selectedIdProject;
    locationController.text = Get.find<HomeController>().projectModel.localisation ?? '';

    await getAllReserves();
    await getTasks();
  }

  Future<void> getAllReserves() async {
    reserves.clear();
    change([], status: RxStatus.loading());
    final result =
        await injector<ReserveRepoImpl>().getAllReservesById(projectId);
    result.fold(
      (failure) {
        change([], status: RxStatus.error(failure.message));
      },
      (data) {
        if (data?.isEmpty ?? true) {
          change([], status: RxStatus.empty());
        } else {
          reserves.assignAll(data!);
          change(reserves, status: RxStatus.success());
        }
      },
    );
  }
  
  /// Get all tasks from API
  Future<void> getTasks() async {
    try {
      final result = await injector<ReserveRepoImpl>().getTasks();
      result.fold(
        (failure) {
          // Handle failure if needed
          print('Failed to fetch tasks: ${failure.message}');
        },
        (data) {
          if (data != null && data.isNotEmpty) {
            taskOptions.assignAll(data);
          }
        },
      );
    } catch (e) {
      print('Error fetching tasks: $e');
    }
  }

  ///ADD Reserve
  Future<void> addReserve({required BuildContext context}) async {
      if (images.isEmpty) {
      Helper.showSnackBar('Veuillez ajouter au moins une image', context, SnackBarType.error);
      return;
    }

    if (markers.isEmpty) {
      Helper.showSnackBar('Veuillez marquer au moins une zone sur le plan', context, SnackBarType.error);
      return;
    }

    final User? user = injector<HiveHelper>().getUser();

    isLoading.toggle();
    try {
      // Upload images if not already uploaded
      for (final image in images) {
        if (!filesId.contains(image)) {
          await uploadFile(image, context);
        }
      }

      // Create the reserve model with the form data
      final reserve = ReserveModel(
        nom: nameController.text.trim(),
        declaration: descriptionController.text.trim(),
        projectId: projectId,
        imagesId: filesId,
        markers: markers,
        priority: selectedPriority.value,
        localisation : locationController.text.trim(),
        userId: user!.id!,
        idFilePlan: selectedFileId,
      );

      final result = await injector<ReserveRepoImpl>().addReserve(reserve);

      await result.fold(
        (l) {
          FailureHelper.instance.handleFailures(l, context);
        },
        (r) async {
          clearData();
          await getAllReserves();
          Helper.showSnackBar('Votre réserve a été créée avec succès', context,
              SnackBarType.success);
          Get.back();
        },
      );
    } catch (e) {
      Helper.showSnackBar('Erreur lors de la création de la réserve: $e',
          context, SnackBarType.error);
      isLoading.toggle();
    } finally {
      clearData();
      isLoading.toggle();
    }
  }

  void clearData() {
    nameController.clear();
    descriptionController.clear();
    locationController.clear();
    dateController.clear();
    startTimeController.clear();
    endTimeController.clear();
    // Clear media and selection data
    images.clear();
    markers.clear();
    pdfPath.value = null;
    clearSelectedZone();
    // Reset uploaded file references and selected plan
    filesId.clear();
    selectedFileId = null;
    // Reset priority and duration to defaults
    selectedPriority.value = 'Moyenne';
    duration.value = '';
    // Notify listeners/UI
    update();
  }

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
        filesId.add(result['fileId']);
        Helper.showSnackBar(
            'Fichier téléchargé avec succès.', context, SnackBarType.success);
      } else {
        Helper.showSnackBar(
            'Échec du téléchargement du fichier.', context, SnackBarType.error);
      }
    } catch (e) {
      Helper.showSnackBar(
          'Erreur lors du téléchargement: $e', context, SnackBarType.error);
    } finally {
      // Use `Navigator.of(context).pop()` directly instead of dialogContext
      if (Navigator.canPop(context)) {
        Navigator.of(context).pop();
      }
    }
  }
}
