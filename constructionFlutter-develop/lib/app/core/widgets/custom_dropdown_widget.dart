import 'package:constructionflutter/app/config/app_text_styles.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../config/app_colors.dart';
import '../../config/app_raduis.dart';

class CustomDropdown extends StatefulWidget {
  final List<String> options;
  final List<String>? ids;
  final Function(String)? onChanged;
  final Color? backgroundColor;
  final String? label;
  final RxString? hint;
  final double? width;

  const CustomDropdown({
    required this.options,
    required this.hint,
    this.ids,
    super.key,
    this.label,
    this.onChanged,
    this.backgroundColor = AppColors.whiteColor400,
    this.width,
  });

  @override
  _CustomDropdownState createState() => _CustomDropdownState();
}

class _CustomDropdownState extends State<CustomDropdown> {
  String? selectedOption;
  String? selectedId;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      // Label display if provided
      if (widget.label != null)
        Text(
          widget.label!,
          style: AppTextStyles.inputTextStyle.copyWith(
            color: Colors.black,
          ),
        ),


      // Dropdown Container
      Container(
        height: 40, // Height for the dropdown
        width: widget.width ?? MediaQuery.of(context).size.width, // Set width based on provided width or screen width
        decoration: BoxDecoration(
          color: widget.backgroundColor,
          borderRadius: const BorderRadius.all(
            Radius.circular(AppBorderRadius.small), // Apply border radius
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(width: 10), // Left padding for the dropdown

            Expanded(
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  hint: Obx(() => Text(
                    widget.hint?.value ?? 'Select an option',
                    style: AppTextStyles.customDropDownStyle.copyWith(fontSize: 12),
                  )),
                  elevation: 2,
                  isExpanded: true,
                  // Add dropdown menu properties to control height and scrolling
                  menuMaxHeight: 300, // Limit the height of the dropdown menu
                  value: selectedOption, // The current selected option
                  onChanged: (String? newValue) {
                    // Check for index and ID safely
                    final index = widget.options.indexOf(newValue!);
                    final id = (widget.ids != null && index >= 0 && index < widget.ids!.length)
                        ? widget.ids![index]
                        : newValue;

                    setState(() {
                      selectedOption = newValue;
                      selectedId = id;
                    });

                    // Call the onChanged function if provided
                    widget.onChanged?.call(id);
                  },
                  icon: const Icon(
                    Icons.arrow_drop_down,
                    color: AppColors.greyColor400,
                  ),
                  // Add dropdown style properties
                  itemHeight: 50, // Set a consistent height for each item
                  dropdownColor: Colors.white, // Background color of the dropdown
                  items: widget.options
                      .asMap()
                      .entries
                      .map<DropdownMenuItem<String>>((entry) {
                    final index = entry.key;
                    final value = entry.value;
                    final id = widget.ids != null ? widget.ids![index] : value;
                    return DropdownMenuItem<String>(
                      value: value,
                      child: Text(
                        value,
                        style: AppTextStyles.customDropDownStyle.copyWith(
                          fontSize: 12,
                          color: Colors.black,
                        ),
                        overflow: TextOverflow.ellipsis, // Handle text overflow
                      ),
                    );
                  })
                      .toList(),
                ),
              ),
            ),
          ],
        ),
      ),
    ],
  );
}
