import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../../config/config.dart';

class ConnectWithWidget extends StatelessWidget {
  final VoidCallback onPressed;
  final String icon;

  const ConnectWithWidget({
    required this.onPressed,
    required this.icon,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final double width = MediaQuery.of(context).size.width;

    return InkWell(
      onTap: onPressed,
      child: Container(
        width: width * 0.13, // Adjust width based on screen size
        height: width * 0.09, // Adjust height based on screen size
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppBorderRadius.small),
          border: Border.all(color: AppColors.primaryColor),
          color: Colors.transparent,
        ),
        child: Center(
          child: SvgPicture.asset(
            icon,
            width: width * 0.04, // Adjust icon width based on screen size
            height: width * 0.04, // Adjust icon height based on screen size
            color: AppColors.primaryColor,
          ),
        ),
      ),
    );
  }
}
