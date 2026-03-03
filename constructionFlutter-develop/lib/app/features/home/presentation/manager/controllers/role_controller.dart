import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../../core/core.dart';
import '../../../../../core/helpers/helpers.dart';
import '../../../home.dart';

class RoleController extends GetxController {
  Map<String, Map<String, bool>> optionsMap = {};

  /// Text editing controllers for project details
  TextEditingController roleController = TextEditingController();

  /// Form keys for each step in the project creation process
  final GlobalKey<FormState> step1FormKey = GlobalKey<FormState>();

  /// Loading
  RxBool isLoading = false.obs;

  /// Array List
  List<String> listOfSlugs = [];

  void clearData() {
    optionsMap.clear();

    listOfSlugs.clear();
  }

  void addSlug(String slug) {
    if (!listOfSlugs.contains(slug)) {
      listOfSlugs.add(slug);
    }
  }

  // Method to remove a slug from the list
  void removeSlug(String slug) {
    if (listOfSlugs.contains(slug)) {
      listOfSlugs.remove(slug);
    }
  }

  Future<void> addRole(BuildContext context) async {
    isLoading.toggle();
    try {
      final result = await injector<HomeRepoImpl>().addRole(
        nameRole: roleController.text,
        slugRole: '',
        permissionSlugs: listOfSlugs,
      );
      await result.fold(
        (l) {
          FailureHelper.instance.handleFailures(l, context);
        },
        (r) async {
          if (r != null) {
            Navigator.of(context).pop();
            isLoading.toggle();
            Helper.showSnackBar('Utilisateur ajouté avec succès.', context, SnackBarType.success);
          }
        },
      );
    } catch (e) {
      Get.snackbar('Error', 'Error during logging in: $e');
    } finally {
      isLoading.toggle();
    }
  }
}
