import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:get/get.dart';

import '../../config/app_colors.dart';
import '../../config/app_raduis.dart';
import '../../config/app_text_styles.dart';

class CustomButton extends StatelessWidget {
  final VoidCallback? onPressed;
  final String title;
  final Color? color;
  final bool? hasBorder;
  final double? width;
  final double? height;
  final BorderSide borderSide;
  final BorderRadius borderRadius;
  final IconData? icon;
  final RxBool isLoading;

  CustomButton({
    required this.onPressed,
    required this.title,
    super.key,
    this.color,
    this.width = double.infinity,
    this.height = 40,
    this.borderSide = const BorderSide(),
    this.borderRadius = const BorderRadius.all(Radius.circular(AppBorderRadius.small)),
    this.icon,
    RxBool? isLoading,
    this.hasBorder = false,
  }) : isLoading = isLoading ?? false.obs;

  @override
  Widget build(BuildContext context) => Obx(
        () => Container(
          width: width ?? MediaQuery.of(context).size.width,
          height: height!,
          decoration: BoxDecoration(
            color: color ?? AppColors.primaryColor,
            borderRadius: borderRadius,
            border: hasBorder! ? Border.all(color: AppColors.primaryColor) : null,
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: () => onPressed!(),
              borderRadius: borderRadius,
              child: Padding(
                padding: const EdgeInsets.all(8.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: isLoading.value
                      ? [_buildLoadingIndicator()]
                      : [
                          if (icon != null)
                            Icon(
                              icon,
                              color: AppColors.white,
                              size: 18,
                            ),
                          if (icon != null) const SizedBox(width: 8.0),
                          Text(title, style: AppTextStyles.textStyleButton.copyWith(color: hasBorder! ? AppColors.primaryColor : Colors.white)),
                        ],
                ),
              ),
            ),
          ),
        ),
      );

  Widget _buildLoadingIndicator() => const Center(
        child: SpinKitFadingCircle(
          color: Colors.white,
          size: 20.0,
        ),
      );
}
