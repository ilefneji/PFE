import 'dart:io';
import 'dart:typed_data';

import 'package:constructionflutter/app/core/helpers/helpers.dart';
import 'package:dio/dio.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../../config/base_url_config.dart';
import '../../../../../config/konnect_config.dart';
import '../../../../../core/enums/enums.dart';
import '../../../../../core/enums/payment_method_enum.dart';
import '../../../../../core/helpers/failure_helper.dart';
import '../../../../../core/helpers/hive_helper.dart';
import '../../../../../core/services/injector.dart';
import '../../../../home/presentation/manager/controllers/home_controller.dart';
import '../../../../konnetpayment/presentation/manager/konnect_payment_controller.dart';
import '../../../../konnetpayment/presentation/pages/konnect_payment_webview.dart';
import '../../../data/models/subscription_model.dart';
import '../../../data/repositories/subscription_repo.dart';
import '../../../data/repositories/subscription_code_repo.dart';

class SubscriptionController extends GetxController
    with StateMixin<List<SubscriptionModel>> {
  final RxList<SubscriptionModel> subscriptionList = <SubscriptionModel>[].obs;
  RxInt nbrNotPaid = 0.obs;
  RxBool isLoading = false.obs;

  // For payment method selection
  final Rx<PaymentMethod> selectedPaymentMethod = PaymentMethod.none.obs;
  
  // For voucher code functionality
  final RxString voucherCode = ''.obs;
  final RxBool isVoucherVerified = false.obs;
  final RxBool isVerifyingVoucher = false.obs;
  final RxString voucherMessage = ''.obs;
  final RxMap<String, dynamic> voucherData = <String, dynamic>{}.obs;
  final TextEditingController voucherCodeController = TextEditingController();

  final RxInt selectedItemSubscription = 0.obs;
  
  // Search functionality
  final RxString searchText = ''.obs;
  final RxList<SubscriptionModel> filteredSubscriptionList = <SubscriptionModel>[].obs;

  @override
  void onClose() {
    voucherCodeController.dispose();
    super.onClose();
  }

  @override
  Future<void> onInit() async {
    super.onInit();
    await getSubscriptionsByProjectId();
    // Listen to search text changes
    searchText.listen((_) => _filterSubscriptions());
  }
  
  /// Get subscriptions by user ID
  Future<void> getSubscriptionsByUserId(int userId, int organizationId) async {
    subscriptionList.clear();
    change([], status: RxStatus.loading());
    final result = await injector<SubscriptionRepoImpl>()
        .getSubscriptionsByUserId(userId,organizationId);
    result.fold(
      (failure) {
        change([], status: RxStatus.error(failure.message));
      },
      (subscriptions) {
        if (subscriptions?.isEmpty ?? true) {
          change([], status: RxStatus.empty());
        } else {
          subscriptionList.assignAll(subscriptions!);
          nbrNotPaid.value = subscriptionList
              .where((element) => element.status == 'unpaid')
              .length;
          _filterSubscriptions(); // Apply initial filter
          change(subscriptionList, status: RxStatus.success());
        }
      },
    );
  }

  /// Get All Project
  Future<void> getSubscriptionsByProjectId() async {
    final int organizationId = injector<HiveHelper>().getUser()?.organizationId ?? -1;
    subscriptionList.clear();
    change([], status: RxStatus.loading());
    final result = await injector<SubscriptionRepoImpl>()
        .getSubscriptionsByProjectId(Get.find<HomeController>().projectModel.id ?? -1,organizationId);
    result.fold(
      (failure) {
        change([], status: RxStatus.error(failure.message));
      },
      (projects) {
        if (projects?.isEmpty ?? true) {
          change([], status: RxStatus.empty());
        } else {
          subscriptionList.assignAll(projects!);
          nbrNotPaid.value = subscriptionList
              .where((element) => element.status == 'unpaid' )
              .length;
          _filterSubscriptions(); // Apply initial filter
          change(subscriptionList, status: RxStatus.success());
        }
      },
    );
  }

  Future<void> paidSubscription(BuildContext context, int idSubscription,
      String konnectIdPaiment, List<int> userIds) async {
    try {
      isLoading.value = true; // Start loading
      final result = await injector<SubscriptionRepoImpl>()
          .paidSubscription(idSubscription, konnectIdPaiment, userIds);

      result.fold(
        (failure) {
          FailureHelper.instance.handleFailures(failure, context);
        },
        (response) {
          if (response != null) {
            getSubscriptionsByProjectId();
            Get.find<HomeController>()
                .getUserProjectPaymentStatus(); // Refresh projects after payment
            Helper.showSnackBar(
              'Votre abonnement a été mis à jour avec succès.',
              context,
              SnackBarType.success,
            );
          }
        },
      );
    } catch (e) {
      Get.snackbar(
          'Erreur', "Erreur lors de la mise à jour de l'abonnement : $e");
    } finally {
      isLoading.value = false; // Stop loading in any case
    }
  }

  // Function to download the PDF to the device
  Future<void> downloadInvoice(int subId) async {
    try {
      // Show loading indicator

      final dio = Dio();
      final String url =
          '${BaseUrlConfig.getBaseUrl}/subscriptions/$subId/invoice';

      // Get download directory
      Directory? downloadsDir;
      if (Platform.isAndroid) {
        // For Android, use the Downloads directory
        downloadsDir = Directory('/storage/emulated/0/Download');
        if (!await downloadsDir.exists()) {
          downloadsDir = await getExternalStorageDirectory();
        }
      } else {
        // For iOS, use the Documents directory
        downloadsDir = await getApplicationDocumentsDirectory();
      }

      if (downloadsDir == null) {
        Get.snackbar(
          'Erreur',
          'Impossible de trouver le répertoire de téléchargement',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
        return;
      }

      // Create a meaningful filename with date and subscription ID
      final String timestamp = DateFormat('yyyyMMdd_HHmmss').format(DateTime.now());
      final String fileName = 'invoice_${subId}_$timestamp.pdf';
      final String filePath = '${downloadsDir.path}/$fileName';

      final Options options = Options(
        headers: {
          HttpHeaders.authorizationHeader:
              'Bearer ${injector<HiveHelper>().getToken()}',
        },
        responseType: ResponseType.bytes,
      );

      final response = await dio.get(url, options: options);

      if (response.statusCode == 200) {
        // Save the file
        final file = File(filePath);
        await file.writeAsBytes(response.data);
        

        // Show success message with option to open the file
        Get.snackbar(
          'Succès',
          'Facture téléchargée avec succès: $fileName',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.green,
          colorText: Colors.white,
          duration: Duration(seconds: 5),

        );
      } else {
        Get.snackbar(
          'Erreur',
          'Échec du téléchargement. Code: ${response.statusCode}',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
      }
    } catch (e) {
      Get.snackbar(
        'Erreur',
        'Erreur lors du téléchargement du PDF: $e',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      print("Erreur lors du téléchargement du PDF: $e");
    }
  }

  Future<void> paidInvoice(
      BuildContext context, SubscriptionModel subscriptionModel) async {
    // Check if a payment method is selected
    if (selectedPaymentMethod.value == PaymentMethod.none) {
      Get.snackbar(
        'Erreur', 
        'Veuillez sélectionner une méthode de paiement',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white
      );
      return;
    }
    
    // Handle voucher code payment method
    if (selectedPaymentMethod.value == PaymentMethod.voucher) {
      // Show voucher dialog - this is handled in the UI
      return;
    }
    
    // Handle Konnect payment method
    final KonnectPaymentController paymentController =
        Get.find<KonnectPaymentController>();
        
    final result = await paymentController.initiatePayment(
      subscriptionId: subscriptionModel.id,
      userIds: subscriptionModel.project?.userProjects
              ?.map((e) => e.userId!)
              .toList() ??
          [],
      receiverWalletId: KonnectConfig.walletId,
      amount: (subscriptionModel.price?.toDouble() ?? 0.0) *
          (subscriptionModel.project?.userProjects?.length ?? 0),
      orderId: 'Subscription-${subscriptionModel.id}',
      firstName: injector<HiveHelper>().getUser()?.firstname ?? '',
      lastName: injector<HiveHelper>().getUser()?.lastname ?? '',
      email: injector<HiveHelper>().getUser()?.email ?? '',
      phoneNumber: injector<HiveHelper>().getUser()?.phone ?? '',
      description:
          'Paiement pour ${subscriptionModel.project?.name} - ${subscriptionModel.project?.userProjects?.length ?? 0} utilisateurs - Mois: ${subscriptionModel.monthName} - ${subscriptionModel.year}',
      acceptedPaymentMethods: ['wallet', 'bank_card', 'e-DINAR'],
    );

    if (result && paymentController.paymentUrl.value != null) {
      await Get.to(
        () => KonnectPaymentWebView(
          userIds: subscriptionModel.project?.userProjects
                  ?.map((e) => e.id!)
                  .toList() ??
              [],
          paymentUrl: paymentController.paymentUrl.value!,
          paymentRef: paymentController.paymentRef.value!,
          onPaymentComplete: (didSucceed) {
            Get.snackbar(
              'Succès',
              'Paiement effectué avec succès',
              snackPosition: SnackPosition.BOTTOM,
              backgroundColor: Colors.green,
              colorText: Colors.white,
            );
            // Refresh data after payment completion
            refreshData();
          },
          subscriptionId: subscriptionModel.id,
        ),
      );
    } else {
      Get.snackbar(
        'Erreur',
        paymentController.error.value ?? 'Échec de l\'initialisation du paiement',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }


  Future<void> paidUsersInvoice(double priceSubscription,
      BuildContext context, UserSubscriptionModel subscriptionModel) async {
    final KonnectPaymentController paymentController =
    Get.find<KonnectPaymentController>();
      final result = await paymentController.initiatePayment(
        userIds:
            [subscriptionModel.userId!],
        receiverWalletId: KonnectConfig.walletId,
        amount: priceSubscription.toDouble() * (subscriptionModel.nbStakeholderPaid ?? 0.0),
        orderId: 'Subscription-users',
        firstName: injector<HiveHelper>().getUser()?.firstname ?? '',
        lastName: injector<HiveHelper>().getUser()?.lastname ?? '',
        email: injector<HiveHelper>().getUser()?.email ?? '',
        phoneNumber: injector<HiveHelper>().getUser()?.phone ?? '',
        description:
        'Paiement pour ${subscriptionModel.nbStakeholderPaid} utilisateurs - Mois: ${subscriptionModel.month} - ${subscriptionModel.year}',
        acceptedPaymentMethods: ['wallet', 'bank_card', 'e-DINAR'],
      );

      if (result && paymentController.paymentUrl.value != null) {
        await Get.to(
              () => KonnectPaymentWebView(
                userIds:
                [subscriptionModel.userId!],
            paymentUrl: paymentController.paymentUrl.value!,
            paymentRef: paymentController.paymentRef.value!,
            onPaymentComplete: (didSucceed) {
              Get.snackbar(
                'Success',
                'Payment successful',
                snackPosition: SnackPosition.BOTTOM,
                backgroundColor: Colors.green,
                colorText: Colors.white,
              );
              // Refresh data after payment completion
              refreshData();
            },
          ),
        );
      } else {
        Get.snackbar(
          'Error',
          paymentController.error.value ?? 'Failed to initiate payment',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
      }

  }

  /// Verify a subscription voucher code
  Future<bool> verifyVoucherCode(BuildContext context) async {
    if (voucherCodeController.text.isEmpty) {
      Helper.showSnackBar(
        'Veuillez saisir un code de bon',
        context,
        SnackBarType.error,
      );
      return false;
    }

    try {
      isVerifyingVoucher.value = true;
      voucherMessage.value = '';
      isVoucherVerified.value = false;
      
      final result = await injector<SubscriptionCodeRepo>()
          .verifySubscriptionCode(voucherCodeController.text);

      return result.fold(
        (failure) {
          voucherMessage.value = failure.message;
          Helper.showSnackBar(
            failure?.message ?? "",
            context,
            SnackBarType.error,
          );
          return false;
        },
        (data) {
          voucherData.assignAll(data);
          voucherMessage.value = 'Code valide: ${data['message'] ?? "Bon valide"}';
          isVoucherVerified.value = true;
          Helper.showSnackBar(
            'Code vérifié avec succès',
            context,
            SnackBarType.success,
          );
          return true;
        },
      );
    } catch (e) {
      voucherMessage.value = 'Erreur lors de la vérification du code: $e';
      Helper.showSnackBar(
        'Erreur lors de la vérification du code: $e',
        context,
        SnackBarType.error,
      );
      return false;
    } finally {
      isVerifyingVoucher.value = false;
    }
  }

  /// Use a subscription voucher code
  Future<bool> useVoucherCode(BuildContext context, int subscriptionId) async {
    if (!isVoucherVerified.value || voucherCodeController.text.isEmpty) {
      Helper.showSnackBar(
        'Veuillez d\'abord vérifier le code',
        context,
        SnackBarType.error,
      );
      return false;
    }

    try {
      isLoading.value = true;
      
      final result = await injector<SubscriptionCodeRepo>()
          .useSubscriptionCode(voucherCodeController.text);

      return result.fold(
        (failure) {
          Helper.showSnackBar(
            failure.message,
            context,
            SnackBarType.error,
          );
          return false;
        },
        (data) {
          // Reset voucher data
          voucherCodeController.clear();
          voucherData.clear();
          isVoucherVerified.value = false;
          voucherMessage.value = '';
          
          // Refresh data after successful voucher use
          refreshData();
          Get.find<HomeController>().getUserProjectPaymentStatus();
          
          Helper.showSnackBar(
            'Paiement par bon effectué avec succès',
            context,
            SnackBarType.success,
          );
          return true;
        },
      );
    } catch (e) {
      Helper.showSnackBar(
        'Erreur lors de l\'utilisation du code: $e',
        context,
        SnackBarType.error,
      );
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  /// Refresh subscription data
  /// This method is called after payment completion to update the subscription list
  Future<void> refreshData() async {
    try {
      isLoading.value = true;
      // Refresh subscription data by fetching the latest data from the server
      await getSubscriptionsByProjectId();
      
      // Update the number of unpaid subscriptions
      nbrNotPaid.value = subscriptionList
          .where((element) => element.status == 'unpaid')
          .length;
          
      // Notify UI that data has been refreshed
      update();
    } catch (e) {
      Get.snackbar(
        'Erreur',
        'Erreur lors du rafraîchissement des données: $e',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      print('Error refreshing subscription data: $e');
    } finally {
      isLoading.value = false;
    }
  }
  
  /// Filter subscriptions based on search text
  void _filterSubscriptions() {
    if (searchText.value.isEmpty) {
      filteredSubscriptionList.assignAll(subscriptionList);
    } else {
      final filtered = subscriptionList.where((subscription) {
        final projectName = subscription.project?.name?.toLowerCase() ?? '';
        return projectName.contains(searchText.value.toLowerCase());
      }).toList();
      filteredSubscriptionList.assignAll(filtered);
    }
  }
  
  /// Update search text
  void updateSearchText(String text) {
    searchText.value = text;
  }
  
  /// Get filtered subscriptions by status
  List<SubscriptionModel> getFilteredSubscriptionsByStatus(String status) {
    return filteredSubscriptionList.where((element) => element.status == status).toList();
  }
}
