import 'package:dotted_border/dotted_border.dart';
import 'package:flutter/material.dart';

import '../../../../config/config.dart';

class DottedBorderWithText extends StatelessWidget {
  final String title;
  final String buttonText;
  final IconData icon;
  final VoidCallback? onTap;

  const DottedBorderWithText({
    required this.title, required this.buttonText, required this.icon, super.key,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: AppTextStyles.inputTextStyle.copyWith(
            color: AppColors.primaryColor,
          ),
        ),
        const SizedBox(height: 3),
        GestureDetector(
          onTap: onTap,
          child: DottedBorder(
            padding: const EdgeInsets.all(8),
            radius: const Radius.circular(30),
            color: AppColors.primaryColor,
            child: Center(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    icon,
                    size: 20,
                    color: AppColors.primaryColor,
                  ),
                  const SizedBox(width: 8), // Add some spacing between icon and text
                  Text(
                    buttonText,
                    style: AppTextStyles.uploadText.copyWith(
                      fontWeight: FontWeight.w500,
                      fontSize: 14,

                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
}
