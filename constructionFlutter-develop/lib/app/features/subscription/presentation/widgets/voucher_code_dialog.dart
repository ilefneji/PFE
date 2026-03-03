import 'package:flutter/material.dart';
import 'package:get/get.dart';


import '../../../../config/app_colors.dart';
import '../../../../config/app_text_styles.dart';
import '../../../../core/enums/enums.dart';
import '../../../../core/helpers/helpers.dart';
import '../../../../core/widgets/custom_button.dart';
import '../../data/models/subscription_model.dart';
import '../manager/controllers/subscription_controller.dart';

class VoucherCodeDialog extends StatelessWidget {
  final SubscriptionModel subscriptionModel;

  const VoucherCodeDialog({
    Key? key,
    required this.subscriptionModel,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<SubscriptionController>();

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 20),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Colors.white, Colors.white.withOpacity(0.95)],
          ),
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 10,
              spreadRadius: 1,
            ),
          ],
        ),
        child: Stack(
          children: [
            Positioned(
              top: 0,
              right: 0,
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  borderRadius: BorderRadius.circular(20),
                  onTap: () {
                    controller.voucherCodeController.clear();
                    controller.voucherData.clear();
                    controller.isVoucherVerified.value = false;
                    controller.voucherMessage.value = '';
                    Get.back();
                  },
                  child: const Padding(
                    padding: EdgeInsets.all(6.0),
                    child: Icon(Icons.close_rounded, color: Colors.grey),
                  ),
                ),
              ),
            ),
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.card_giftcard,
                  size: 48,
                  color: Color(0xff2196F3),
                ),
                const SizedBox(height: 16),
                Text(
                  'Code Voucher',
                  style: AppTextStyles.appBarStyle.copyWith(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: AppColors.black,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'Entrez votre code voucher pour payer votre abonnement',
                  textAlign: TextAlign.center,
                  style: AppTextStyles.appBarStyle.copyWith(
                    fontSize: 14,
                    color: Colors.grey[700],
                  ),
                ),
                const SizedBox(height: 24),
                TextField(
                  controller: controller.voucherCodeController,
                  decoration: InputDecoration(
                    hintText: 'Entrez votre code',
                    prefixIcon: const Icon(Icons.vpn_key, color: Color(0xff2196F3)),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: const BorderSide(color: Colors.grey),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: const BorderSide(color: Color(0xff2196F3), width: 2),
                    ),
                  ),
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 16, letterSpacing: 1.5),
                ),
                const SizedBox(height: 8),
                Obx(() => controller.voucherMessage.value.isNotEmpty
                    ? Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8.0),
                        child: Text(
                          controller.voucherMessage.value,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: controller.isVoucherVerified.value
                                ? Colors.green
                                : Colors.red,
                            fontSize: 12,
                          ),
                        ),
                      )
                    : const SizedBox.shrink()),
                const SizedBox(height: 24),
                Row(
                  children: [
                    Expanded(
                      child: Obx(() => CustomButton(
                            title: controller.isVoucherVerified.value
                                ? 'Utiliser'
                                : 'Vérifier',
                            onPressed: () async {
                              if (controller.isVoucherVerified.value) {
                                // Use the voucher code
                                final success = await controller.useVoucherCode(
                                    context, subscriptionModel.id!);
                                if (success) {
                                  // Show success message
                                  Helper.showSnackBar(
                                    'Abonnement payé avec succès via code voucher',
                                    context,
                                    SnackBarType.success,
                                  );
                                  Get.back(); // Close dialog on success
                                }
                              } else {
                                // Verify the voucher code
                                await controller.verifyVoucherCode(context);
                              }
                            },
                            isLoading: controller.isVerifyingVoucher ,
                          )),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                TextButton(
                  onPressed: () {
                    // Reset voucher data
                    controller.voucherCodeController.clear();
                    controller.voucherData.clear();
                    controller.isVoucherVerified.value = false;
                    controller.voucherMessage.value = '';
                    Get.back();
                  },
                  child: Text(
                    'Annuler',
                    style: TextStyle(color: Colors.grey[700]),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
