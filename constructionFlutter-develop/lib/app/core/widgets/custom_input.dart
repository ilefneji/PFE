import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../config/app_colors.dart';
import '../../config/app_raduis.dart';
import '../../config/app_text_styles.dart';

class CustomInputField extends StatefulWidget {
  final String? hintText;
  final IconData? icon;
  final ValueChanged<String>? onChanged;
  final TextEditingController? controller;
  final bool obscureText;
  final TextStyle hintStyle;
  final Color backgroundColor;
  final String? suffixText;
  final IconData? suffixIcon;
  final String? label;
  final double width;
  final double height;
  final bool? isRequired;
  final bool isNumber;
  final List<TextInputFormatter>? textInputFormatter;
  final bool? enabled;
  final String? Function(String?)? validator;
  final FocusNode? focusNode;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final bool isParagraph;

  const CustomInputField({
    this.hintText,
    super.key,
    this.icon,
    this.onChanged,
    this.controller,
    this.obscureText = false,
    this.hintStyle = AppTextStyles.inputTextStyle,
    this.backgroundColor = AppColors.whiteColor400,
    this.textInputFormatter,
    this.enabled = true,
    this.suffixText,
    this.suffixIcon,
    this.label,
    this.height = 40.0,
    this.width = double.infinity,
    this.isRequired = false,
    this.isNumber = false,
    this.validator,
    this.focusNode,
    this.keyboardType,
    this.textInputAction,
    this.isParagraph = false,
  });

  @override
  _CustomInputFieldState createState() => _CustomInputFieldState();
}

class _CustomInputFieldState extends State<CustomInputField> {
  bool _isPasswordVisible = false;
  bool _hasError = false; // Track if there's an error
  String? _errorMessage; // Store the error message

  void _togglePasswordVisibility() {
    setState(() {
      _isPasswordVisible = !_isPasswordVisible;
    });
  }

  void _setError(bool hasError, [String? errorMessage]) {
    setState(() {
      _hasError = hasError;
      _errorMessage = errorMessage;
    });
  }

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
          Stack(
            alignment: Alignment.center,
            children: [
              Container(
                width: widget.width,
                height: widget.isParagraph ? widget.height * 3 : widget.height,
                // Adjust height for paragraph mode
                decoration: BoxDecoration(
                  color: widget.backgroundColor,
                  borderRadius: const BorderRadius.all(
                      Radius.circular(AppBorderRadius.small)),
                ),
                // Add padding for text
              ),
              Container(
                width: widget.width,
                padding:
                    const EdgeInsets.only(left: 10,bottom: 3), // Add responsive padding
                height: widget.isParagraph ? widget.height * 3 : widget.height,
                child: TextFormField(
                  keyboardType: widget.keyboardType ??
                      (widget.isNumber
                          ? TextInputType.number
                          : (widget.isParagraph
                              ? TextInputType.multiline
                              : TextInputType.text)),
                  textInputAction: widget.isParagraph
                      ? TextInputAction.newline
                      : widget.textInputAction,
                  validator: (value) {
                    final error = widget.validator != null
                        ? widget.validator!(value)
                        : null;
                    _setError(error != null, error);
                    return error;
                  },
                  focusNode: widget.focusNode,
                  textAlignVertical: widget.isParagraph ? TextAlignVertical.top : TextAlignVertical.center,
                  controller: widget.controller,
                  onChanged: widget.onChanged,
                  obscureText: widget.obscureText && !_isPasswordVisible,
                  inputFormatters: widget.textInputFormatter ?? [],
                  enabled: widget.enabled,
                  maxLines: widget.isParagraph ? null : 1,
                  minLines: widget.isParagraph ? 3 : 1,
                  scrollPhysics: const BouncingScrollPhysics(),
                  decoration: InputDecoration(
                    errorStyle: AppTextStyles.inputTextStyle.copyWith(
                      color: Colors.red,
                      fontSize: 0,
                    ),
                    hintText: widget.hintText,
                    hintStyle: widget.hintStyle,
                    labelStyle: widget.hintStyle.copyWith(color: Colors.black),
                    prefixIcon: widget.icon != null ? Icon(widget.icon) : null,
                    border: InputBorder.none,
                    suffixIcon: widget.obscureText
                        ? IconButton(
                            icon: Icon(
                              _isPasswordVisible
                                  ? Icons.visibility
                                  : Icons.visibility_off,
                              color: AppColors.greyColor400,
                              size: 15,
                            ),
                            onPressed: _togglePasswordVisibility,
                          )
                        : (widget.suffixText != null ||
                                widget.suffixIcon != null)
                            ? widget.suffixText != null
                                ? Padding(
                                    padding: const EdgeInsets.only(top: 12.0),
                                    child: Text(
                                      widget.suffixText!,
                                      style: AppTextStyles.inputTextStyle,
                                    ),
                                  )
                                : Icon(
                                    widget.suffixIcon,
                                    color: AppColors.greyColor400,
                                  )
                            : null,
                  ),
                ),
              ),
            ],
          ),
          if (_hasError &&
              _errorMessage !=
                  null) // Display error message if there's an error
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8.0),
              child: SizedBox(
                width: widget.width,
                child: Text(
                  _errorMessage!,
                  style: AppTextStyles.inputTextStyle.copyWith(
                    color: Colors.red,
                    fontSize: 9,
                  ),
                ),
              ),
            ),
        ],
      );
}
