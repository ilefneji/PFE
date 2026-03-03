import 'dart:async';

import 'package:constructionflutter/app/core/helpers/helpers.dart';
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
import '../../../data/models/gallery_model.dart';
import '../../../data/models/taskControl_model.dart';
import '../../../data/repositories/reserve_repo.dart';

class CentrePartageController extends GetxController {
  /// index

  RxList<GalleryModel> gallery = <GalleryModel>[].obs;
  RxList<ControlTaskModel> referenceList = <ControlTaskModel>[].obs;

  int projectId = 0;

  //

  @override
  Future<void> onInit() async {
    super.onInit();
    projectId = Get.find<HomeController>().selectedIdProject;
    await getGallery();
    await getReferences();
  }

  Future<void> getGallery() async {
    gallery.clear();
    final result =
        await injector<CentrePartageRepoImpl>().getGallery(projectId);
    result.fold(
      (failure) {},
      (data) {
        if (data?.isEmpty ?? true) {
        } else {
          gallery.assignAll(data!);
        }
      },
    );
  }
  Future<void> getReferences() async {
    referenceList.clear();
    final result =
    await injector<CentrePartageRepoImpl>().getReferences();
    result.fold(
          (failure) {},
          (data) {
        if (data?.isEmpty ?? true) {
        } else {
          referenceList.assignAll(data!);
        }
      },
    );
  }
}
