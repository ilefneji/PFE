import 'package:constructionflutter/app/core/helpers/helpers.dart';
import 'package:flutter/material.dart';

import '../../config/config.dart';

class CustomDatePickerField extends StatefulWidget {
  final String hintText;
  final IconData? icon;
  final BuildContext context;
  final ValueChanged<DateTime>? onChanged;
  final TextStyle hintStyle;
  final Color backgroundColor;
  final String? label;
  final double width;
  final double height;
  final bool? isRequired;
  final bool? enabled;
  final String? Function(String?)? validator; // Validator function
  final TextEditingController? controller;

  const CustomDatePickerField({
    super.key,
    required this.hintText,
    required this.context,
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
  _CustomDatePickerFieldState createState() => _CustomDatePickerFieldState();
}

class _CustomDatePickerFieldState extends State<CustomDatePickerField> {
  DateTime? _selectedDate;
  bool _hasError = false; // Track if there's an error
  String? _errorMessage; // Store the error message

  @override
  void initState() {
    super.initState();
    // Initialize _selectedDate with the provided default value
    _selectedDate = null;
  }
  
  void _setError(bool hasError, [String? errorMessage]) {
    setState(() {
      _hasError = hasError;
      _errorMessage = errorMessage;
    });
  }

  Future<void> _selectDate() async {
    final DateTime? picked = await showDatePicker(
      context: widget.context,
      initialDate: _selectedDate ?? DateTime.now(),
      firstDate: DateTime(1900),
      lastDate: DateTime(2101),
    );

    if (picked != null) {
      setState(() {
        _selectedDate = picked;
        widget.onChanged?.call(picked); // Trigger onChanged callback
        widget.controller?.text = Helper.formatDate(picked); // Update controller's text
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
          onTap: _selectDate,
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
              Container(
                width: widget.width,
                padding: const EdgeInsets.only(left: 10),
                child: TextFormField(
                  controller: widget.controller,
                  validator: (value) {
                    final error = widget.validator != null ? widget.validator!(value) : null;
                    _setError(error != null, error);
                    return error;
                  },
                  textAlignVertical: TextAlignVertical.center,
                  enabled: false,
                  decoration: InputDecoration(
                    errorStyle: AppTextStyles.inputTextStyle.copyWith(
                      color: Colors.red,
                      fontSize: 0, // Hide the default error message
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
                    isDense: true,
                    contentPadding: const EdgeInsets.symmetric(vertical: 0),
                    suffixIcon: const Icon(
                      Icons.calendar_today_rounded,
                      color: AppColors.greyColor400,
                      size: 20,
                    ),
                    suffixIconConstraints: BoxConstraints(
                      minHeight: widget.height,
                      minWidth: 40,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        if (_hasError && _errorMessage != null) // Display error message if there's an error
          Container(
            margin: const EdgeInsets.only(bottom: 3.0),
            width: widget.width,
            child: Text(
              _errorMessage!,
              style: AppTextStyles.inputTextStyle.copyWith(
                color: Colors.red,
                fontSize: 9,
              ),
            ),
          ),
      ],
    );
}
