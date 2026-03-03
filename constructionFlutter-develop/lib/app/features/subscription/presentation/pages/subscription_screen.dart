import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../config/config.dart';
import '../../../../core/widgets/custom_appbar.dart';
import '../../../../core/widgets/custom_loading_widget.dart';
import '../../../../core/widgets/empty_data_widget.dart';
import '../manager/controllers/subscription_controller.dart';
import '../widgets/subscription_card_widget.dart';

class SubscriptionScreen extends StatelessWidget {
  const SubscriptionScreen({super.key});
  
  // Use lazy initialization for controller
  SubscriptionController get controller => Get.find<SubscriptionController>();

  @override
  Widget build(BuildContext context) {
    final GlobalKey<ScaffoldState> scaffoldKey = GlobalKey<ScaffoldState>();

    return Scaffold(
      backgroundColor: Colors.white,
      key: scaffoldKey,
      resizeToAvoidBottomInset: true,
      appBar: CustomAppBar(
        title: 'Abonnement',
        scaffoldKey: scaffoldKey,
      ),
      body: controller.obx(
        (data) => const SubscriptionCardWidget(),
        onLoading: const _LoadingState(),
        onEmpty: const _EmptyState(),
        onError: (error) => _ErrorState(errorMessage: error!),
      ),
    );
  }
}

// Extracted widgets for better reusability and maintainability
class _LoadingState extends StatelessWidget {
  const _LoadingState();
  
  @override
  Widget build(BuildContext context) => const Center(
    child: LoadingWidget(),
  );
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();
  
  @override
  Widget build(BuildContext context) => const Center(
    child: EmptyDataMessage(
      title: 'Aucun abonnement disponible',
    ),
  );
}

class _ErrorState extends StatelessWidget {
  const _ErrorState({required this.errorMessage});
  
  final String errorMessage;
  
  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(16.0),
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Colors.white, Colors.white.withOpacity(0.95)],
          ),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.black.withOpacity(0.05)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 8,
              offset: const Offset(0, 2),
            )
          ],
        ),
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.error_outline,
              color: AppColors.danger,
              size: 48,
            ),
            const SizedBox(height: 12),
            Text(
              errorMessage,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppColors.danger,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
