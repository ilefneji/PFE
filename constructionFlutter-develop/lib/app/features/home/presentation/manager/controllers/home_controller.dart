import 'dart:async';

import 'package:constructionflutter/app/core/helpers/helpers.dart';
import 'package:constructionflutter/app/features/home/data/models/project.dart';
import 'package:constructionflutter/app/features/home/data/models/user-project-payment-model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../../config/config.dart';
import '../../../../../core/core.dart';
import '../../../../../core/services/permission.dart';
import '../../../../login/data/models/user.dart';
import '../../../data/models/permission_model.dart';
import '../../../data/models/planning.dart';
import '../../../data/repositories/home_repo.dart';
import '../../../domain/services/permission_service.dart';

class HomeController extends GetxController
    with StateMixin<List<ProjectModel>> {
  // Project ID
  int selectedIdProject = 0;

  // Form keys
  final GlobalKey<FormState> step1FormKey = GlobalKey<FormState>();

  // Text Controllers
  final TextEditingController projectNameController = TextEditingController();
  final TextEditingController projectDescriptionController =
      TextEditingController();
  final TextEditingController projectLocationController =
      TextEditingController();
  final TextEditingController budgetController = TextEditingController();
  final TextEditingController projectDurationController =
      TextEditingController();
  final TextEditingController projectEndDateController =
      TextEditingController();
  final TextEditingController projectStartDateController =
      TextEditingController();

  // Project Location
  String latitude = '';
  String longitude = '';

  // Project Data
  final RxList<XFile> projectFiles = <XFile>[].obs;
  String selectedDurationUnit = LanguageGlobalVar.DAY.tr;
  final List<int> listIdActivity = [];
  final List<int> listIdPlanning = [];

  // UI State
  final RxBool isLoading = false.obs;
  final RxInt selectedItem = 0.obs;
  final RxInt selectedItemHome = 0.obs;

  // Data Lists
  final RxList<ProjectModel> projectList = <ProjectModel>[].obs;
  final RxList<Planning> planningList = <Planning>[].obs;
  final RxList<UserProjectPaymentModel> paymentStatusList =
      <UserProjectPaymentModel>[].obs;
  ProjectModel projectModel = ProjectModel();

  // Stakeholders

  PermissionProjectModel permissionModel = PermissionProjectModel();


  @override
  Future<void> onInit() async {
    super.onInit();
    await PermissionManager.handlePermissionsOnStartup();
    await getUserProjectPaymentStatus();

    await getAllProjects();
  }

  Future<void> getAllProjects() async {
    try {
      projectList.clear();
      change([], status: RxStatus.loading());

      final result = await injector<HomeRepoImpl>().getAllProjects();
      result.fold(
        (failure) => change([], status: RxStatus.error(failure.message)),
        (projects) {
          if (projects?.isEmpty ?? true) {
            change([], status: RxStatus.empty());
          } else {
            projectList.assignAll(projects!);
            change(projectList, status: RxStatus.success());
          }
        },
      );
    } catch (e) {
      change([], status: RxStatus.error('Une erreur est survenue'));
    }
  }

  Future<void> deleteProject(int idProject) async {
    try {
      isLoading.value = true;
      final result = await injector<HomeRepoImpl>().deleteProject(idProject);

      result.fold(
        (failure) => Helper.showNotification(failure.message),
        (project) async {
          await getAllProjects();
          Helper.showNotification('Projet supprimé avec succès');
        },
      );
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> updateRedirection() async {
    projectNameController.text = projectModel.name ?? '';
    projectDescriptionController.text = projectModel.description ?? '';
    projectLocationController.text = projectModel.localisation ?? '';
    budgetController.text =
        Helper.formatWithPeriods(projectModel.budget.toString());
    projectDurationController.text = projectModel.delai.toString();
    projectStartDateController.text = Helper.formatDate(
        DateTime.parse(projectModel.startDate ?? DateTime.now().toString()));
    projectEndDateController.text = Helper.formatDate(
        DateTime.parse(projectModel.endDate ?? DateTime.now().toString()));
    selectedDurationUnit = projectModel.delaiUnity ?? '';
    latitude = projectModel.latitude ?? '';
    longitude = projectModel.longitude ?? '';

    listIdActivity.clear();
    listIdActivity.addAll(
        projectModel.activityProjects?.map((e) => e.activityId!).toList() ??
            []);

    listIdPlanning.clear();
    listIdPlanning
        .addAll(projectModel.plannings?.map((e) => e.id!).toList() ?? []);

    planningList.value = projectModel.plannings ?? [];
    await Get.toNamed(AppRoutes.ADD_PROJECT, arguments: {'isUpdate': true});
  }

  Future<void> updateProject(BuildContext context) async {
    try {
      isLoading.value = true;
      final result = await injector<HomeRepoImpl>().updateProject(
        ProjectModel(
          id: projectModel.id,
          name: projectNameController.text,
          description: projectDescriptionController.text,
          startDate: Helper.textToIsoFormat(projectStartDateController.text),
          endDate: Helper.textToIsoFormat(projectEndDateController.text),
          budget: Helper.stringToInt(budgetController.text),
          localisation: projectLocationController.text,
          latitude: latitude,
          longitude: longitude,
          delai: int.tryParse(projectDurationController.text),
          delaiUnity: selectedDurationUnit,
          color: 'color',
          listIdPlannings: listIdPlanning,
          isActive: true,
        ),
      );

      await result.fold(
        (failure) => FailureHelper.instance.handleFailures(failure, context),
        (project) async {
          if (project != null) {
            clearData();
            await getAllProjects();
            await Get.offNamed(AppRoutes.HOME);
            Helper.showSnackBar(
              'Votre projet a été mis à jour avec succès',
              context,
              SnackBarType.success,
            );
          }
        },
      );
    } catch (e) {
      Helper.showSnackBar(
        'Une erreur est survenue lors de la mise à jour',
        context,
        SnackBarType.error,
      );
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> archiveProject(BuildContext context, int idProject) async {
    try {
      isLoading.value = true;
      final result = await injector<HomeRepoImpl>().archiveProject(idProject);

      result.fold(
        (failure) => Helper.showSnackBar(
          failure.message,
          context,
          SnackBarType.error,
        ),
        (response) async {
          if (response != null) {
            clearData();
            await getAllProjects();
            await Get.offNamed(AppRoutes.HOME);
            Helper.showSnackBar(
              'Projet archivé avec succès',
              context,
              SnackBarType.success,
            );
          }
        },
      );
    } catch (e) {
      Helper.showSnackBar(
        'Une erreur est survenue lors de l\'archivage',
        context,
        SnackBarType.error,
      );
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> addProject({required BuildContext context}) async {
    try {
      isLoading.value = true;
      final User? currentUser =
          injector<HiveHelper>().getUser(); // Get the current user
      final result = await injector<HomeRepoImpl>().addProject(
        ProjectModel(
          organizationId: currentUser?.organizationId,
          name: projectNameController.text,
          description: projectDescriptionController.text,
          startDate: Helper.textToIsoFormat(projectStartDateController.text),
          endDate: Helper.textToIsoFormat(projectEndDateController.text),
          budget: Helper.stringToInt(budgetController.text),
          localisation: projectLocationController.text,
          latitude: latitude,
          longitude: longitude,
          delai: int.tryParse(projectDurationController.text),
          delaiUnity: selectedDurationUnit,
          activityProjects: listIdActivity
              .map((e) => ActivityProjects(activityId: e))
              .toList(),
          listIdPlannings: listIdPlanning,
          color: 'color',
          isActive: true,
        ),
      );

      await result.fold(
        (failure) => {
          Helper.showSnackBar(
            failure.message,
            context,
            SnackBarType.error,
          )
        },
        (project) async {
          if (project != null) {
            clearData();
            await getAllProjects();
            await Get.offNamed(AppRoutes.HOME);
            isLoading.value = false;
            Helper.showSnackBar(
              'Votre projet a été créé avec succès',
              context,
              SnackBarType.success,
            );
          }
        },
      );
    } catch (e) {
      Helper.showSnackBar(
        'Une erreur est survenue lors de la création',
        context,
        SnackBarType.error,
      );
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> getUserProjectPaymentStatus() async {
    try {
      paymentStatusList.clear();

      final result =
          await injector<HomeRepoImpl>().getUserProjectPaymentStatus();
      result.fold(
        (failure) => null,
        (paymentStatus) {
          if (paymentStatus?.isEmpty ?? true) {
          } else {
            paymentStatusList.assignAll(paymentStatus!);

            // Update UI or notify listeners if needed
            update();

            // Log success for debugging
            debugPrint(
                'Payment status loaded successfully: ${paymentStatus.length} items');
          }
        },
      );
    } catch (e) {
      // Handle any unexpected errors
      debugPrint('Error in getUserProjectPaymentStatus: $e');
      change(null, status: RxStatus.error('Une erreur est survenue'));
    }
  }

  void clearData() {
    projectNameController.clear();
    projectDescriptionController.clear();
    projectLocationController.clear();
    budgetController.clear();
    projectDurationController.clear();
    projectEndDateController.clear();
    projectStartDateController.clear();
    isLoading.isFalse;
    latitude = '';
    longitude = '';
    selectedDurationUnit = LanguageGlobalVar.DAY.tr;

    listIdActivity.clear();
    listIdPlanning.clear();
    planningList.clear();
    projectFiles.clear();

    projectModel = ProjectModel();
  }

  void calculateEndDate() {
    final int duration = int.tryParse(projectDurationController.text) ?? 0;
    if (duration <= 0) return;

    final int years =
        (selectedDurationUnit == LanguageGlobalVar.YEAR.tr) ? duration : 0;
    final int months =
        (selectedDurationUnit == LanguageGlobalVar.MONTH.tr) ? duration : 0;
    final int days =
        (selectedDurationUnit == LanguageGlobalVar.DAY.tr) ? duration : 0;

    final DateTime startDate = DateTime.parse(projectStartDateController.text);
    final DateTime endDate =
        Helper.addDurationToDateTime(startDate, days, months, years);
    projectEndDateController.text = Helper.formatDate(endDate);
  }

  Future<void> uploadFile(XFile file, BuildContext context, {int? id}) async {
    late BuildContext dialogContext;

    unawaited(
      showDialog(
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
      ),
    );

    try {
      final result = await Helper.uploadFile(file);
      final int fileId = result['fileId'];

      if (fileId != 0) {
        final result = await injector<HomeRepoImpl>().addPlanning(
          Planning(
            name: 'Programme de base',
            description: 'Programme de base',
            fileId: fileId,
            parentId: id,
          ),
        );

        Navigator.of(dialogContext).pop();

        result.fold(
          (failure) => FailureHelper.instance.handleFailures(failure, context),
          (response) {
            final newPlanning = Planning(
              name: 'Programme de base',
              description: 'Programme de base',
              fileId: fileId,
              id: response['id'],
              parentId: id,
            );
            planningList.add(newPlanning);
            listIdPlanning.add(response['id']);
            planningList.refresh();
          },
        );
      } else {
        Navigator.of(dialogContext).pop();
        Helper.showSnackBar(
          'Échec du téléchargement du fichier',
          context,
          SnackBarType.error,
        );
      }
    } catch (e) {
      Navigator.of(dialogContext).pop();
      Helper.showSnackBar(
        'Une erreur est survenue lors du téléchargement',
        context,
        SnackBarType.error,
      );
    }
  }

  Future<void> updatePlanning(Planning plan, BuildContext context) async {
    try {
      isLoading.value = true;
      final result = await injector<HomeRepoImpl>().updatePlanning(plan);

      result.fold(
        (failure) => FailureHelper.instance.handleFailures(failure, context),
        (response) {
          if (response != null) {
            Helper.showSnackBar(
              'Programme mis à jour avec succès',
              context,
              SnackBarType.success,
            );
          }
        },
      );
    } catch (e) {
      Helper.showSnackBar(
        'Une erreur est survenue lors de la mise à jour',
        context,
        SnackBarType.error,
      );
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> deletePlanning(int idPlanning) async {
    try {
      isLoading.value = true;
      final result = await injector<HomeRepoImpl>().deletePlanning(idPlanning);

      result.fold(
        (failure) => Helper.showNotification(failure.message),
        (response) {
          planningList.removeWhere((e) => e.id == idPlanning);
          listIdPlanning.remove(idPlanning);
          Helper.showNotification('Programme supprimé avec succès');
        },
      );
    } catch (e) {
      Helper.showNotification('Une erreur est survenue lors de la suppression');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> getProjectNameAndPermissions() async {
    try {
      isLoading.value = true;
      final User? currentUser = injector<HiveHelper>().getUser();
      final result = await injector<HomeRepoImpl>()
          .getProjectNameAndPermissions(
              selectedIdProject, currentUser?.id ?? 0);

      result.fold(
        (failure) => Helper.showNotification(failure.message),
        (data) {
          permissionModel = data;
        },
      );
    } catch (e) {
      Helper.showNotification(
          'Une erreur est survenue lors de la récupération des permissions');
    } finally {
      isLoading.value = false;
    }
  }

  @override
  void onClose() {
    projectNameController.dispose();
    projectDescriptionController.dispose();
    projectLocationController.dispose();
    budgetController.dispose();
    projectDurationController.dispose();
    projectEndDateController.dispose();
    projectStartDateController.dispose();
    super.onClose();
  }
}
