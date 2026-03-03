import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../config/app_text_styles.dart';
import '../language/language_global.dart';

class CustomStepWidget extends StatelessWidget {
  final String title;
  final int? stepNumber;
  final String? subTitle;
  final List<Widget> contentWidgets;
  final GlobalKey<FormState>? formKey;

  const CustomStepWidget({
    required this.title,
    required this.contentWidgets,
    this.stepNumber,
    this.subTitle,
    super.key,
    this.formKey,
  });

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 8.0),
    child: SingleChildScrollView(
      child: Form(
        key: formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              title,
              style: AppTextStyles.stepWidgetStyle.copyWith(fontSize: 18),
            ),

            // Conditionally show SizedBox and step number
            if (stepNumber != null) ...[
              const SizedBox(height: 7.0),
              Text(
                '${LanguageGlobalVar.STEP.tr} $stepNumber :',
                style: AppTextStyles.stepWidgetStyle.copyWith(fontSize: 16),
              ),
            ],

            // Conditionally show SizedBox and subtitle
            if (subTitle != null) ...[
              const SizedBox(height: 4.0),
              Text(
                subTitle!,
                style: AppTextStyles.stepWidgetStyle.copyWith(
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],

            const SizedBox(height: 12), // Always show before the content
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: contentWidgets,
            ),
          ],
        ),
      ),
    ),
  );
}
