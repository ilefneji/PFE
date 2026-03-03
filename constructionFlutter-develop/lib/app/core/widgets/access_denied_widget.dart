import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:constructionflutter/app/core/widgets/custom_button.dart';

import '../../config/app_colors.dart';

class AccessDeniedWidget extends StatelessWidget {
  final String message;

  final String title;

  final String buttonText;

  final VoidCallback? onButtonPressed;

  final IconData icon;

  const AccessDeniedWidget({
    super.key,
    this.onButtonPressed,
    this.icon = Icons.lock_outline,
    this.title = 'Accès refusé',
    this.message = "Vous n'avez pas la permission d'accéder à cette ressource.",
    this.buttonText = 'Fermer',
  });

  @override
  Widget build(BuildContext context) => Container(
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Icon container with gradient background
              Container(
                width: 90,
                height: 90,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      AppColors.primaryColor.withOpacity(0.1),
                      Colors.red.shade50,
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primaryColor.withOpacity(0.2),
                      blurRadius: 15,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: Icon(
                  icon,
                  color: AppColors.primaryColor,
                  size: 45,
                ),
              ),
              const SizedBox(height: 22),

              // Title with enhanced styling
              Text(
                title,
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  color: Colors.grey.shade800,
                  letterSpacing: -0.5,
                ),
              ),
              const SizedBox(height: 12),

              // Message with improved readability
              Text(
                message,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.grey.shade600,
                  height: 1.5,
                  letterSpacing: 0.2,
                ),
              ),
              const SizedBox(height: 24),


            ],
          ),
        ),
      );
}
