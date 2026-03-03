import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';

import '../../../../config/config.dart';
import '../../../../config/konnect_config.dart';
import '../../../../core/enums/payment_method_enum.dart';
import '../../../../core/helpers/hive_helper.dart';
import '../../../../core/services/injector.dart';
import '../../../../core/widgets/custom_appbar.dart';
import '../../../../core/widgets/custom_avatar_widget.dart';
import '../../../../core/widgets/custom_avatars_list.dart';
import '../../../../core/widgets/custom_button.dart';
import '../../../../core/widgets/custom_loading_widget.dart';
import '../../../../core/widgets/empty_data_widget.dart';
import '../../../konnetpayment/presentation/manager/konnect_payment_controller.dart';
import '../../../konnetpayment/presentation/pages/konnect_payment_webview.dart';
import '../../data/models/subscription_model.dart';
import '../manager/controllers/subscription_controller.dart';
import '../widgets/subscription_card_widget.dart';
import '../widgets/voucher_code_dialog.dart';

class PaimentScreen extends StatelessWidget {
  const PaimentScreen({super.key});

  // Use lazy initialization for controller
  SubscriptionController get controller => Get.find<SubscriptionController>();

  @override
  Widget build(BuildContext context) {
    final GlobalKey<ScaffoldState> scaffoldKey = GlobalKey<ScaffoldState>();
    final Map<String, dynamic> args = Get.arguments ?? {};
    final SubscriptionModel? subscriptionModel = args['subscription'];
    

    return Scaffold(
        backgroundColor: Colors.white,
        key: scaffoldKey,
        resizeToAvoidBottomInset: true,
        appBar: CustomAppBar(
          title: 'Paiement',
          scaffoldKey: scaffoldKey,
        ),
        body: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildSubscriptionCard(context, subscriptionModel!),
              const SizedBox(
                height: 12,
              ),
              Text(
                'Méthodes de paiement',
                style: AppTextStyles.detailProjectStyle.copyWith(
                  color: Colors.black,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(
                height: 12,
              ),
              _buildPaimentLine(
                  context, subscriptionModel.id ?? 0, PaymentMethod.konnect),
              const SizedBox(height: 12),
              _buildPaimentLine(
                  context, subscriptionModel.id ?? 0, PaymentMethod.voucher),
              const Spacer(),
              Padding(
                padding: const EdgeInsets.only(bottom: 20.0),
                child: CustomButton(
                  title: subscriptionModel.status == 'unpaid'
                      ? 'Payer'
                      : 'Voir la facture',
                  onPressed: () async {
                    if (subscriptionModel.status == 'unpaid') {
                      if (controller.selectedPaymentMethod.value == PaymentMethod.voucher) {
                        _showVoucherDialog(context, subscriptionModel);
                      } else {
                        controller.paidInvoice(context, subscriptionModel);
                      }
                    } else {
                      controller.downloadInvoice(subscriptionModel.id ?? 0);
                    }
                  },
                ),
              ),
            ],
          ),
        ));
  }
}

// Widget to display individual subscription details
Widget _buildSubscriptionCard(BuildContext context, SubscriptionModel sub) =>
    Container(
      height: 200,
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
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildHeaderRow(sub),
              const SizedBox(height: 12),
              _buildProjectDescription(sub),
              const SizedBox(height: 12),
              _buildAvatarRow(sub),
              const SizedBox(height: 12),

              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.black.withOpacity(0.05)),
                ),
                padding: const EdgeInsets.all(10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildPaymentInfoTitle(),
                    const SizedBox(height: 6),
                    _buildPaymentDetails(sub),
                    const SizedBox(height: 16),
                  ],
                ),
              ),
              const SizedBox(height: 12),

              // Add some bottom padding
            ],
          ),
        ),
      ),
    );

Widget _buildHeaderRow(SubscriptionModel sub) => Row(
      children: [
        const Icon(Icons.calendar_today_rounded, size: 18, color: AppColors.grey),
        const SizedBox(width: 8),
        Text(
          'Mois ${sub.monthName ?? ''} - ${sub.year ?? ''}',
          style: AppTextStyles.activityCardStyle.copyWith(
            fontWeight: FontWeight.w500,
            fontSize: 16,
            color: AppColors.black,
          ),
        ),
      ],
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
          avatars: subscriptionModel.project?.userProjects
                  ?.map(
                    (n) => CustomAvatar(
                      firstname: n.user?.firstname,
                      lastname: n.user?.lastname,
                      path: n.user?.image?.path,
                      radius: 10,
                    ),
                  )
                  .toList() ??
              [],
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
        _buildAlignedPaymentInfo('Nombre de parties prenantes',
            '${sub.project?.userProjects?.length ?? 0}'),
        const SizedBox(height: 5),
        _buildAlignedPaymentInfo(
            "Coût d'une partie prenante", "${sub.price ?? 0} DT / Mois"),
        const SizedBox(height: 7),
        _buildAlignedPaymentInfo(
          'Montant total',
          '${(sub.price ?? 0) * (sub.project?.userProjects?.length ?? 0)} DT / Mois',
          isBold: true,
        ),
        const SizedBox(height: 12),
      ],
    );

Widget _buildAlignedPaymentInfo(String label, String value,
        {bool isBold = false}) =>
    Row(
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

// Show voucher code dialog
void _showVoucherDialog(BuildContext context, SubscriptionModel subscriptionModel) {
  showDialog(
    context: context,
    builder: (BuildContext context) {
      return VoucherCodeDialog(subscriptionModel: subscriptionModel);
    },
  );
}

Widget _buildPaimentLine(
  BuildContext context,
  int idSub,
  PaymentMethod paymentMethod,
) {
  // Get the controller instance
  final controller = Get.find<SubscriptionController>();

  return Obx(() {
    // Check if this payment method is selected
    final isSelected = controller.selectedPaymentMethod.value == paymentMethod;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () {
          // Set this payment method as selected
          controller.selectedPaymentMethod.value = paymentMethod;
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            color: AppColors.greyCard,
            border: Border.all(
              color: isSelected ? const Color(0xff1b6fd0) : Colors.transparent,
              width: 2,
            ),
            boxShadow: isSelected
                ? [
                    BoxShadow(
                      color: const Color(0xff1b6fd0).withOpacity(0.2),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ]
                : [],
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 6.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    SizedBox(
                      width: MediaQuery.of(context).size.width * 0.25,
                      child: AspectRatio(
                        aspectRatio: 2.5, // Width to height ratio
                        child: SvgPicture.asset(
                          paymentMethod.iconPath,
                        ),
                      ),
                    ),
                  ],
                ),
                if (isSelected)
                  const Padding(
                    padding: EdgeInsets.only(left: 8.0),
                    child: Icon(Icons.check_circle, color: Color(0xff1b6fd0)),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  });
}
