import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_advanced_avatar/flutter_advanced_avatar.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';

import '../../config/app_colors.dart';
import '../../config/base_url_config.dart';

class CustomAvatar extends StatelessWidget {
  final String? path;
  final String? firstname;
  final String? lastname;
  final double radius;
  final double borderWidth;
  final Color borderColor;
  final Color textColor;
  final bool isActive; // Determines if the avatar is active

  const CustomAvatar({
    this.firstname,
    this.lastname,
    super.key,
    this.path,
    this.radius = 50.0,
    this.borderWidth = 2.0,
    this.borderColor = AppColors.primaryColor,
    this.textColor = Colors.white,
    this.isActive = true, // Default to active
  });

  // Custom cache manager with a 7-day duration
  static final CacheManager _customCacheManager = CacheManager(
    Config(
      'imageKeyConstruction',
      stalePeriod: const Duration(days: 7),
    ),
  );

  @override
  Widget build(BuildContext context) {
    // Determine if the border is white to apply the shadow
    final bool isWhiteBorder = borderColor == Colors.white;

    // Shadow effect when the border color is white
    final List<BoxShadow> boxShadows = isWhiteBorder
        ? [
      BoxShadow(
        color: Colors.black.withOpacity(0.3),
        blurRadius: 5,
        offset: const Offset(0, 2), // Shadow position
      ),
    ]
        : [];

    return Container(
      width: radius * 2,
      height: radius * 2,
      decoration: BoxDecoration(
        color: borderColor,

        shape: BoxShape.circle,
        boxShadow: boxShadows,
        border: Border.all(
          color:  borderColor,
          width: borderWidth,
        ),
      ),
      child: isActive
          ? (path != null
          ? CachedNetworkImage(
        imageUrl: '${BaseUrlConfig.getBaseUrl}/${path!}',
        fit: BoxFit.cover,
        imageBuilder: (context, imageProvider) => CircleAvatar(
          backgroundImage: imageProvider,
          backgroundColor: Colors.transparent,
        ),
        placeholder: (context, url) => Center(
          child: CircularProgressIndicator(strokeWidth: borderWidth),
        ),
        errorWidget: (context, url, error) => Icon(
          Icons.error,
          size: radius, // Icon proportional to radius
          color: Colors.red,
        ),
        cacheManager: _customCacheManager,
      )
          : AdvancedAvatar(
        style: TextStyle(
          color: textColor,
          fontSize: radius * 1, // Text size proportional to radius
        ),
        size: radius * 1.9, // Avatar size matches container
        name: '$firstname $lastname',
        decoration: BoxDecoration(
          color: borderColor,
          shape: BoxShape.circle,
        ),
      ))
          :  Center(
        child: Icon(
          Icons.person,
          color: AppColors.white,
          size: radius*1.5 , // Icon proportional to radius
        ),
      ),
    );
  }
}
