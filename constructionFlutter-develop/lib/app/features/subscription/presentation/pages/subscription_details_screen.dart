import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../config/config.dart';
import '../../../../core/core.dart';
import '../../../../core/widgets/custom_avatar_widget.dart';
import '../../../../core/widgets/custom_avatars_list.dart';
import '../../data/models/subscription_model.dart';
import '../manager/controllers/subscription_controller.dart';

class SubscriptionDetailScreen extends StatelessWidget {
  const SubscriptionDetailScreen({
    required this.title, 
    required this.status, 
    super.key
  });

  final String title;
  final String status;
  
  // Use lazy initialization for controller and scaffoldKey
  GlobalKey<ScaffoldState> get scaffoldKey => GlobalKey<ScaffoldState>();
  SubscriptionController get controller => Get.find<SubscriptionController>();

  @override
  Widget build(BuildContext context) =>  controller.obx(
          (data) => _buildSubscriptionList(context, data),
          onLoading: const Center(child: LoadingWidget()),
          onEmpty: const Center(
            child: EmptyDataMessage(
              title: 'Aucune donnée disponible',
            ),
          ),
          onError: (error) => Center(child: Text(error!)),

      );
      
  // Extracted method for better readability
  Widget _buildSubscriptionList(BuildContext context, List<SubscriptionModel>? data) {
    final Size screenSize = MediaQuery.of(context).size;
    
    return SizedBox(
      height: screenSize.height,
      width: screenSize.width,
      child: RefreshIndicator(
        onRefresh: controller.refreshData,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 8.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
            // Search field
            CustomInputField(
              label: 'Rechercher par nom de projet',
              hintText: 'Tapez le nom du projet...',
              icon:  Icons.search,
              onChanged: (value) => controller.updateSearchText(value),
            ),


            const SizedBox(height: 10),
            // Filtered subscription list
            Obx(() {
              final filteredData = controller.getFilteredSubscriptionsByStatus(status);
              
              if (filteredData.isEmpty) {
                return const Padding(
                  padding: EdgeInsets.only(top: 20.0),
                  child: Center(
                    child: Text('Aucun abonnement trouvé pour cette catégorie'),
                  ),
                );
              }
              
              return Column(
                children: [
                  ...filteredData.map(
                    (sub) => Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8.0),
                      child: _buildSubscriptionCard(context, sub),
                    ),
                  ),
                  // Add some bottom padding to ensure good scrolling experience
                  const SizedBox(height: 20),
                ],
              );
            }),
            ],
          ),
        ),
      ),
      ));
  }

  // Widget to display individual subscription details
  Widget _buildSubscriptionCard(BuildContext context, SubscriptionModel sub) {
    final bool isUnpaid = sub.status == 'unpaid';
    // Adjust card height to prevent overflow
    const double cardHeight = 283;
    
    return Container(
      height: cardHeight,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.greyCard, Colors.white],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.black.withOpacity(0.05)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildHeaderRow(sub),
            const SizedBox(height: 12),
            _buildProjectDescription(sub),
            const SizedBox(height: 12),
            _buildAvatarRow(sub),
            const SizedBox(height: 6),
            _buildPaymentInfoTitle(),
            const SizedBox(height: 6),
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.black.withOpacity(0.05)),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              child: _buildPaymentDetails(sub),
            ),
            const SizedBox(height: 16),
            _buildPaymentButton(context, sub),
            // Add some bottom padding
            const SizedBox(height: 4),
          ],
        ),
      ),
    );
  }

  Widget _buildHeaderRow(SubscriptionModel sub) => Row(
        children: [
          const Icon(Icons.calendar_today_rounded, size: 18, color: AppColors.grey),
          const SizedBox(width: 8),
          Text(
            'Mois ${sub.monthName} - ${sub.year}',
            style: AppTextStyles.activityCardStyle.copyWith(
              fontWeight: FontWeight.w500,
              fontSize: 16,
              color: AppColors.black,
            ),
          ),
          const Spacer(),
          if (sub.status == 'unpaid') _buildNotPaid(),
        ],
      );

  Widget _buildNotPaid() => DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8.0),
          color: AppColors.danger.withOpacity(0.4),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 2.0, horizontal: 6),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.error_outline_rounded,
                color: AppColors.danger,
                size: 18,
              ),
              const SizedBox(width: 4),
              Text(
                'Non payé',
                style: AppTextStyles.cardStyle.copyWith(
                  color: AppColors.danger,
                  fontSize: 10,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      );

  Widget _buildProjectDescription(SubscriptionModel sub) => Text(
        sub.project?.name ?? '',
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: AppTextStyles.activityCardStyle.copyWith(
          fontWeight: FontWeight.w500,
          fontSize: 14,
          color: AppColors.black,
        ),
      );

  Widget _buildAvatarRow(SubscriptionModel subscriptionModel) => Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          AvatarRow(
            avatars: subscriptionModel.project?.userProjects?.map(
                  (n) => CustomAvatar(
                    firstname: n.user?.firstname,
                    lastname: n.user?.lastname,
                    path: n.user?.image?.path,
                    radius: 10,
                  ),
            ).toList() ?? [],
          ),

        ],
      );

  Widget _buildPaymentInfoTitle() => Text(
        'Information de paiement',
        style: AppTextStyles.activityCardStyle.copyWith(
          fontWeight: FontWeight.w500,
          fontSize: 14,
          color: AppColors.black,
        ),
      );

  Widget _buildPaymentDetails(SubscriptionModel sub) => Column(
        children: [
          _buildAlignedPaymentInfo('Nombre de parties prenantes', '${sub.project?.userProjects?.length ?? 0}'),
          const SizedBox(height: 5),
          _buildAlignedPaymentInfo('Coût d’une partie prenante', '${sub.price ?? 0} DT / Mois'),
          const SizedBox(height: 7),
          _buildAlignedPaymentInfo('Montant total', '${(sub.price ?? 0) * (sub.project?.userProjects?.length ?? 0)} DT / Mois', isBold: true),
          const SizedBox(height: 10),

        ],
      );

  Widget _buildAlignedPaymentInfo(String label, String value, {bool isBold = false}) => Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 6,
            child: Text(
              label,
              style: AppTextStyles.activityCardStyle.copyWith(
                fontWeight: FontWeight.w500,
                fontSize: 12,
                color: AppColors.grey,
              ),
            ),
          ),
          const SizedBox(width: 5),
          Text(
            ':',
            style: AppTextStyles.activityCardStyle.copyWith(
              fontWeight: FontWeight.w500,
              fontSize: 12,
              color: AppColors.grey,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            flex: 3,
            child: Text(
              value,
              style: AppTextStyles.activityCardStyle.copyWith(
                fontWeight: isBold ? FontWeight.bold : FontWeight.w500,
                fontSize: isBold ? 14 : 12,
                color: isBold ? AppColors.black : AppColors.grey,
              ),
            ),
          ),
        ],
      );

  Widget _buildPaymentButton(BuildContext context, SubscriptionModel sub) => Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          CustomButton(
            width: sub.status =='unpaid' ? 80 : 110,
            title: sub.status =='unpaid' ? 'Payer' : 'Voir Facture',
            onPressed: () {

              sub.status =='unpaid' ?   Get.toNamed(AppRoutes.PAIMENT , arguments: {
                'subscription': sub,
              }) :controller.downloadInvoice(sub.id ?? 0, ); // Download invoice
              //  controller.paidSubscription(context, sub.id ?? 0); // Pass subscription ID for payment
            },
            isLoading: controller.isLoading,
          ),
        ],
      );

}
