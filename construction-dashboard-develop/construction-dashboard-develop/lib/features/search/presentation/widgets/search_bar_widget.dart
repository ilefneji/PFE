import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/search_controller.dart';
import '../../../../core/theme/app_colors.dart';

class SearchBarWidget extends StatelessWidget {
  final GlobalSearchController searchController;
  final bool showInAppBar;
  
  const SearchBarWidget({
    Key? key, 
    required this.searchController,
    this.showInAppBar = true,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      width: showInAppBar ? 300 : double.infinity,
      height: 40,
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: TextField(
        controller: searchController.textController,
        onChanged: searchController.onSearchQueryChanged,
        decoration: InputDecoration(
          hintText: 'search_hint'.tr,
          prefixIcon: const Icon(Icons.search, color: Colors.grey),
          suffixIcon: Obx(() => searchController.searchQuery.value.isNotEmpty
            ? IconButton(
                icon: const Icon(Icons.close, color: Colors.grey),
                onPressed: searchController.clearSearch,
              )
            : const SizedBox.shrink(),
          ),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(vertical: 8),
        ),
      ),
    );
  }
}
