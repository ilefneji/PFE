import 'package:constructionflutter/app/config/app_text_styles.dart';
import 'package:flutter/material.dart';

class CustomTileDetails extends StatelessWidget {
  final String title;
  final bool hasIcon;
  final VoidCallback? onTap;

  const CustomTileDetails({
    super.key,
    required this.title,
    this.hasIcon = true,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: onTap, // Adding onTap functionality
      title: Text(
        title,
        style: AppTextStyles.settingsStyle, // Custom text color
      ),
      tileColor: Colors.white, // White background for ListTile
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero), // No border
      trailing: hasIcon ? const Icon(Icons.chevron_right_outlined) : null,
    );
  }
}
