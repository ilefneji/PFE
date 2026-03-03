import 'package:constructionflutter/app/config/app_colors.dart';
import 'package:flutter/material.dart';

class CustomCheckBox extends StatelessWidget {
  final bool value;
  final Function(bool) onChanged;
  final bool? Function(bool?)? validator; // Validator function

  const CustomCheckBox({
    super.key, // Corrected the typo
    required this.value,
    required this.onChanged,
    this.validator, // Validator added
  });

  @override
  Widget build(BuildContext context) => Transform.scale(
      scale: 1.1,
      child: Checkbox(
        activeColor: AppColors.primaryColor,
        value: value,
        onChanged: (val) => onChanged(val!),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(3.0),
        ),
        side: MaterialStateBorderSide.resolveWith(
              (states) => BorderSide(color: !value ? AppColors.greyColor400 : Colors.transparent),
        ),
      ),
    );
}
