import 'dart:async';

import 'package:constructionflutter/app/core/helpers/helpers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../../config/app_colors.dart';
import '../../../../../config/app_text_styles.dart';
import '../../../../../core/enums/enums.dart';
import '../../../../../core/services/injector.dart';
import '../../../../events/data/models/control_rapport_model.dart';
import '../../../../events/data/models/pv_model.dart';
import '../../../../home/presentation/manager/controllers/home_controller.dart';
import '../../../data/repositories/event_report_repo.dart';

class EventRapportController extends GetxController
    with StateMixin<List<EventRapportModel>> {
  final RxList<EventRapportModel> eventRapportList = <EventRapportModel>[].obs;
  final RxList<PvModel> pvList = <PvModel>[].obs;
  RxBool isLoading = false.obs;

  @override
  Future<void> onInit() async {
    super.onInit();
    // Optionally fetch all EventRapports for a default projectId here
    await getAllRapportByProjectId(); // Uncomment and provide a projectId if needed
    await getAllPvCommentByProjectId();
  }

  /// Fetch all EventRapports for a given project and update RxList and state
  Future<void> getAllRapportByProjectId() async {
    isLoading.value = true;
    try {
      final result = await injector<EventRapportRepoImpl>()
          .getAllRapportByProjectId(
              Get.find<HomeController>().projectModel.id ?? -1);
      result.fold(
        (failure) {
          change(null, status: RxStatus.error(failure.message));
        },
        (eventRapports) {

          eventRapportList.assignAll(eventRapports ?? []);
          if (eventRapportList.isEmpty) {
            change([], status: RxStatus.empty());
          } else {
            change(eventRapportList, status: RxStatus.success());
          }
        },
      );
    } catch (e) {
      change(null,
          status: RxStatus.error(
              'Erreur lors de la récupération des EventRapports: $e'));
    } finally {
      isLoading.value = false;
    }
  }
  Future<void> getAllPvCommentByProjectId() async {
    isLoading.value = true;
    try {
      final result = await injector<EventRapportRepoImpl>()
          .getAllPvCommentByProjectId(
              Get.find<HomeController>().projectModel.id ?? -1);
      result.fold(
        (failure) {
          change(null, status: RxStatus.error(failure.message));
        },
        (pvs) {

          pvList.assignAll(pvs ?? []);

        },
      );
    } catch (e) {
      change(null,
          status: RxStatus.error(
              'Erreur lors de la récupération des EventRapports: $e'));
    } finally {
      isLoading.value = false;
    }
  }

  /// Get a single EventRapport by ID from the current list
  EventRapportModel? getEventRapportById(int id) {
    try {
      return eventRapportList.firstWhereOrNull(
          (EventRapport) => EventRapport.id == id);
    } catch (e) {
      return null;
    }
  }
}
