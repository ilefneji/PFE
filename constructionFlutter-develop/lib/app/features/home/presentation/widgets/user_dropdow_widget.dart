import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../config/config.dart';
import '../pages/add-role/add_role_screen.dart';

class UserRoleDropdown extends StatefulWidget {
  final List<String> options;
  final List<String>? ids;
  final Function(String)? onChanged;
  final Color? backgroundColor;
  final String? label;
  final RxString? hint;
  final double? width;

  const UserRoleDropdown({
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
  _UserRoleDropdownState createState() => _UserRoleDropdownState();
}

class _UserRoleDropdownState extends State<UserRoleDropdown> {
  String? selectedOption;
  String? selectedId;
  String? selectedValue; // Define selectedValue

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      if (widget.label != null)
        Text(
          widget.label!,
          style: AppTextStyles.inputTextStyle.copyWith(
            color: Colors.black,
          ),
        ),
      SizedBox(
        height: 29,
        width: widget.width != null ? widget.width! : MediaQuery.of(context).size.width,
        child: DropdownButtonHideUnderline(
          child: DropdownButton2<String>(
            isExpanded: true,
            hint: Row(
              children: [
                Expanded(
                  child: Text(
                    widget?.hint?.value ?? '', // Display the hint text
                    style: AppTextStyles.customDropDownStyle.copyWith(fontSize: 12),
                  ),
                ),
              ],
            ),
            items: [
              ...widget.options
                  .map((String item) => DropdownMenuItem<String>(
                value: item,
                child: Row(
                  children: [
                      Radio<String>(
                        activeColor: AppColors.primaryColor,
                        value: item,
                        groupValue: selectedValue,
                        onChanged: (String? value) {
                          setState(() {
                            selectedValue = value;
                          });
                          if (widget.onChanged != null) {
                            final index = widget.options.indexOf(value!);
                            final id = widget.ids != null ? widget.ids![index] : value;
                            widget.onChanged!(id!);
                          }
                        },
                      ),
                    const SizedBox(width: 8), // Add space between radio button and text
                    Text(
                      item,
                      style: AppTextStyles.customDropDownStyle.copyWith(
                        fontSize: 12,
                        color: Colors.black,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),)
                  .toList(),
                DropdownMenuItem<String>(
                  value: 'Ajouter',
                  child: Row(
                    children: [
                      const SizedBox(width: 12),
                      const Icon(
                        Icons.add_circle,
                        color: AppColors.primaryColor,
                        size: 16,
                      ),
                      const SizedBox(width: 8),
                      Text('Ajouter un nouveau rôle',
                          style: AppTextStyles.customDropDownStyle.copyWith(
                              fontSize: 12,
                              color: AppColors.primaryColor,
                              fontWeight: FontWeight.w500
                          )),
                    ],
                  ),
                ),
            ],
            value: selectedValue,
            // Use selectedValue
            onChanged: (String? value) {
              setState(() {
                selectedValue = value; // Update selectedValue
              });
              if (widget.onChanged != null && !(value?.contains('Ajouter') ?? true)) {
                final index = widget.options.indexOf(value!);
                final id = widget.ids != null ? widget.ids![index] : value;
                widget.onChanged!(id!);
              }else{
                Get.to(const AddRoleScreen());
              }
            },

            buttonStyleData: ButtonStyleData(
              padding: const EdgeInsets.only(left: 14, right: 14),
              decoration: BoxDecoration(
                color: widget.backgroundColor,
                borderRadius: const BorderRadius.all(Radius.circular(AppBorderRadius.small)),
              ),
              elevation: 2,
            ),
            iconStyleData: const IconStyleData(
              icon: Icon(
                Icons.keyboard_arrow_down_rounded,
              ),
              iconSize: 14,
              iconEnabledColor: AppColors.greyColor400,
              iconDisabledColor: AppColors.greyColor400,
            ),
            dropdownStyleData: DropdownStyleData(
              maxHeight: 500,
              width: MediaQuery.of(context).size.width - 30,
              decoration: BoxDecoration(
                color: widget.backgroundColor,
                borderRadius: const BorderRadius.all(Radius.circular(AppBorderRadius.small)),
              ),
              scrollbarTheme: const ScrollbarThemeData(
                radius: Radius.circular(40),

              ),
            ),
            menuItemStyleData: const MenuItemStyleData(
              height: 40,
              padding: EdgeInsets.only(left: 14, right: 14),
            ),
          ),
        ),
      ),
    ],
  );
}
