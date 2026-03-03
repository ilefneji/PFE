import 'package:flutter/material.dart';

import '../../config/app_colors.dart';
import '../../config/app_text_styles.dart';

class ReserveCountWidget extends StatelessWidget {
  final int countOfReserve;
  const ReserveCountWidget({required this.countOfReserve, super.key});

  @override
  Widget build(BuildContext context) {
    final bool hasReserve = countOfReserve > 0;
    final Color reserveColor = hasReserve ? AppColors.danger : AppColors.success;
    final String reserveText = hasReserve ? ' Réserve' : 'Pas de Réserve';

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Container(
          width: hasReserve ? 93 : 111,
          height: 24,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(5.0),
            color: hasReserve ? const Color(0xffFEE2E2) : const Color(0xffDCFCE7),
          ),
          child: Center(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  hasReserve ? Icons.error_outline_rounded : Icons.check_circle_outline_rounded,
                  color: reserveColor,
                  size: 16,
                ),
                const SizedBox(width: 5),
                Row(
                  children: [
                    // Display count in bold if hasReserve is true
                    if (hasReserve)
                      Text(
                        '$countOfReserve',
                        style: AppTextStyles.cardStyle.copyWith(
                          color: reserveColor,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    // Display "Réserve" or "Pas de Réserve"
                    Text(
                      reserveText,
                      style: AppTextStyles.cardStyle.copyWith(
                        color: reserveColor,
                        fontSize: 10,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
