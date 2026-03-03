import 'package:flutter/material.dart';

import '../../../../config/config.dart';

class EventWidget extends StatelessWidget {
  const EventWidget({super.key});

  @override
  Widget build(BuildContext context) => Container(
        decoration: BoxDecoration(
          color: AppColors.greyCard,
          borderRadius: BorderRadius.circular(AppBorderRadius.small),
        ),
        child: Padding(
          padding:  EdgeInsets.all(8.0),
          child: Column(
            children: [
              Row(
                children: [
                  Container(
                    height: 23,
                    width: 23,
                    decoration:  const BoxDecoration(
                      color: AppColors.primaryColor,
                      shape: BoxShape.circle,
                    ),
                  ),SizedBox(width: 10,),
                   Column(
                    mainAxisAlignment: MainAxisAlignment.start,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                       Text(
                        'Event Name',
                        style: AppTextStyles.cardStyle.copyWith(fontSize: 13),
                      ),
                      Text(
                        '09:00   -   11:00   Ville, Adresse',
                        style: AppTextStyles.cardStyle.copyWith(color: AppColors.greyColor400 , fontSize: 10),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ));
}
