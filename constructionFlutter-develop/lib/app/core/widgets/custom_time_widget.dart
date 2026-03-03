import 'package:constructionflutter/app/core/helpers/helpers.dart';
import 'package:flutter/material.dart';

import '../../config/config.dart';

class CustomTimePickerField extends StatefulWidget {
  final String hintText;
  final IconData? icon;
  final BuildContext context;
  final ValueChanged<TimeOfDay>? onChanged;
  final TextStyle hintStyle;
  final Color backgroundColor;
  final String? label;
  final double width;
  final double height;
  final bool? isRequired;
  final bool? enabled;
  final String? Function(String?)? validator; // Validator function
  final TextEditingController? controller;

  const CustomTimePickerField({
    required this.hintText,
    required this.context,
    super.key,
    this.icon,
    this.onChanged,
    this.hintStyle = AppTextStyles.inputTextStyle,
    this.backgroundColor = AppColors.whiteColor400,
    this.enabled = true,
    this.label,
    this.width = double.infinity,
    this.height = 40.0,
    this.isRequired = false,
    this.validator,
    this.controller, // New parameter for default value
  });

  @override
  _CustomTimePickerFieldState createState() => _CustomTimePickerFieldState();
}

class _CustomTimePickerFieldState extends State<CustomTimePickerField> {
  TimeOfDay? _selectedTime;

  @override
  void initState() {
    super.initState();
    // Initialize _selectedTime with the provided default value
    _selectedTime = null;
  }

  Future<void> _selectTime() async {
    final TimeOfDay? picked = await showTimePicker(
      context: widget.context,
      initialTime: _selectedTime ?? TimeOfDay.now(),
    );

    if (picked != null) {
      setState(() {
        _selectedTime = picked;
        widget.onChanged?.call(picked); // Trigger onChanged callback
        widget.controller?.text = Helper.formatTime(picked); // Update controller's text
      });
    }
  }

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (widget.label != null)
            Text(
              widget.label!,
              style: AppTextStyles.inputTextStyle.copyWith(color: Colors.black),
            ),
          GestureDetector(
            onTap: _selectTime,
            child: Stack(
              children: [
                Container(
                  width: widget.width,
                  height: widget.height,
                  decoration: BoxDecoration(
                    color: widget.backgroundColor,
                    borderRadius: BorderRadius.circular(AppBorderRadius.small),
                  ),
                ),
                TextFormField(
                  controller: widget.controller,
                  validator: widget.validator,
                  // Apply validator here
                  textAlignVertical: TextAlignVertical.top,
                  enabled: false,
                  decoration: InputDecoration(
                    contentPadding: EdgeInsets.symmetric(vertical: 5, horizontal: 10),
                    errorStyle: AppTextStyles.inputTextStyle.copyWith(
                      color: Colors.red,
                      fontSize: 9,
                    ),
                    hintText: widget.hintText,
                    hintStyle: widget.hintStyle,
                    labelStyle: MaterialStateTextStyle.resolveWith(
                      (Set<MaterialState> states) {
                        if (states.contains(MaterialState.disabled)) {
                          return widget.hintStyle.copyWith(color: Colors.black);
                        } else {
                          return widget.hintStyle.copyWith(color: Colors.black);
                        }
                      },
                    ),
                    prefixIcon: widget.icon != null ? Icon(widget.icon) : null,
                    border: InputBorder.none,
                    suffixIcon: const Padding(
                      padding: EdgeInsets.only(right: 0, bottom: 5, left: 10),
                      child: Icon(
                        Icons.access_time_rounded,
                        color: AppColors.greyColor400,
                        size: 20,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      );
}
