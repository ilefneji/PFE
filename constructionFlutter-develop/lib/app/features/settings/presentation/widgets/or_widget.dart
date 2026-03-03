import 'package:constructionflutter/app/config/app_colors.dart';
import 'package:flutter/material.dart';

class DividerWithOr extends StatelessWidget {
  const DividerWithOr({super.key});

  @override
  Widget build(BuildContext context) => Padding(
        padding: EdgeInsets.only(left: 30, right: 30, top: 15),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Expanded(
              child: Divider(
                color: AppColors.greyColor400.withOpacity(0.5),
              ),
            ),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 8.0),
              child: Text(
                'OU',
                style: TextStyle(
                  fontFamily: 'Helvetica',
                  color: Colors.black,
                  fontSize: 12,
                ),
              ),
            ),
            Expanded(
              child: Divider(
                color: AppColors.greyColor400.withOpacity(0.5),
              ),
            ),
          ],
        ),
      );
}
