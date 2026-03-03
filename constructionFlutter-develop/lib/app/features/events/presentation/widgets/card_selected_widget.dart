import 'package:flutter/material.dart';

import '../../../../config/app_text_styles.dart';
import '../../../activity/activity.dart';

class CardSelectedActivityWidget extends StatelessWidget {
  final ActivityModel? activityModel;
  final VoidCallback onDelete;

  const CardSelectedActivityWidget({
    required this.onDelete,
    required this.activityModel,
    super.key,
  });

  @override
  Widget build(BuildContext context) => DecoratedBox(
        decoration: BoxDecoration(
          color: const Color(0xffe4e4e7e4),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 5, horizontal: 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    activityModel?.name ?? '',
                    style: AppTextStyles.activityCardStyle.copyWith(
                      color: const Color(0xff18181B),
                      fontSize: 12,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                  const SizedBox(width: 5,),
                  GestureDetector(
                    onTap: onDelete,
                    child: const Icon(
                      Icons.cancel_outlined,
                      color: Color(0xff18181B),
                      size: 15,
                    ),
                  ),
                ],
              ),

            ],
          ),
        ),
      );
}
