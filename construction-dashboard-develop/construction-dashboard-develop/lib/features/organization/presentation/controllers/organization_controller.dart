import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../core/theme/app_colors.dart';
import '../../domain/entities/organization.dart';
import '../../domain/repositories/organization_repository.dart';

class OrganizationController extends GetxController {
  final OrganizationRepository _repository;
  final RxList<Organization> organizations = <Organization>[].obs;
  final RxList<Organization> filteredOrganizations = <Organization>[].obs;
  final RxBool isLoading = false.obs;
  final TextEditingController searchController = TextEditingController();

  OrganizationController(this._repository);

  @override
  void onInit() {
    super.onInit();
    fetchOrganizations();
  }

  Future<void> fetchOrganizations() async {
    isLoading.value = true;
    try {
      organizations.value = await _repository.getOrganizations();
      filteredOrganizations.value = organizations;
    } finally {
      isLoading.value = false;
    }
  }
  
  void searchOrganizations(String query) {
    if (query.isEmpty) {
      filteredOrganizations.value = organizations;
      return;
    }
    
    final lowercaseQuery = query.toLowerCase();
    filteredOrganizations.value = organizations.where((org) {
      return org.name.toLowerCase().contains(lowercaseQuery);
    }).toList();
  }

  Future<void> createOrganization(Organization organization) async {
    await _repository.createOrganization(organization);
    await fetchOrganizations();
  }

  Future<void> deleteOrganization(int id) async {
    try {
      await _repository.deleteOrganization(id);
      await fetchOrganizations();
      Get.snackbar(
        'success'.tr,
        'organization_deleted'.tr,
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: AppColors.successColor,
        colorText: AppColors.white,
      );
    } catch (e) {
      Get.snackbar(
        'error'.tr,
        'error_deleting_organization'.tr,
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: AppColors.error,
        colorText: AppColors.white,
      );
    }
  }

  Future<void> updateOrganization(Organization organization) async {
    await _repository.updateOrganization(organization);
    await fetchOrganizations();
  }
  
  @override
  void onClose() {
    searchController.dispose();
    super.onClose();
  }
}
