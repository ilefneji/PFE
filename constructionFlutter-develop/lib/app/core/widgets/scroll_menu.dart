import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../config/app_colors.dart';
import '../../config/app_raduis.dart';
import '../../config/app_text_styles.dart';

/// A widget that displays a horizontal scrollable menu with selectable items.
class MenuScrollWidget extends StatelessWidget {
  /// Callback to notify the parent widget when a menu item is selected.
  final Function(int) onItemSelected;

  /// List of menu item labels.
  final List<String> menuItems;

  /// Reactive index to track the selected menu item.
  final RxInt selectedIndex = 0.obs;

  MenuScrollWidget({
    required this.onItemSelected, required this.menuItems, super.key,
  });

  @override
  Widget build(BuildContext context) => Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16 , vertical: 8),
      child: SizedBox(
        height: 32,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          itemCount: menuItems.length,
          itemBuilder: (context, index) => Obx(() => MenuOption(
              optionName: menuItems[index],
              isSelected: selectedIndex.value == index,
              onTap: () {
                selectedIndex.value = index; // Update selected index
                onItemSelected(index); // Trigger callback
              },
            )),
          separatorBuilder: (BuildContext context, int index) => const SizedBox(width: 1),
        ),
      ),
    );
}

/// A widget that represents an individual selectable menu option.
class MenuOption extends StatelessWidget {
  /// The label for the menu option.
  final String optionName;

  /// Callback to handle tap interactions.
  final VoidCallback onTap;

  /// Whether the menu option is currently selected.
  final bool isSelected;

  const MenuOption({
    required this.optionName, required this.onTap, required this.isSelected, super.key,
  });

  @override
  Widget build(BuildContext context) {
    // Determine background and text colors based on the selection state.
    final Color backgroundColor = isSelected ? AppColors.primaryColor : Colors.transparent;
    final Color textColor = isSelected ? AppColors.white : AppColors.greyColor400;

    return InkWell(
      onTap: onTap,
      child: Container(
        height: 32,
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(AppBorderRadius.large),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 15),
        alignment: Alignment.center,
        child: Text(
          optionName,
          style: AppTextStyles.navMenuStyle.copyWith(
            color: textColor,
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }
}
