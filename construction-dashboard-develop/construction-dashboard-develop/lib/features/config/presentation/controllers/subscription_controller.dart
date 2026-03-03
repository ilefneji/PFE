import 'dart:io' if (dart.library.html) 'dart:html' as html;
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../domain/entities/subscription.dart';
import '../../domain/repositories/config_repository.dart';

class SubscriptionController extends GetxController {
  final ConfigRepository _configRepository;
  
  SubscriptionController(this._configRepository);

  final RxList<SubscriptionModel> subscriptions = <SubscriptionModel>[].obs;
  final RxList<SubscriptionModel> subscriptionHistory = <SubscriptionModel>[].obs;
  final Rx<SubscriptionModel?> selectedSubscription = Rx<SubscriptionModel?>(null);
  
  final RxBool isLoading = false.obs;
  final RxBool isCreating = false.obs;
  final RxBool isUpdating = false.obs;
  final RxBool isDeleting = false.obs;
  final RxString errorMessage = ''.obs;

  @override
  void onInit() {
    super.onInit();
    fetchSubscriptions();
  }

  Future<void> fetchSubscriptions() async {
    print('Fetching subscriptions...');
    isLoading.value = true;
    errorMessage.value = '';
    
    try {
      final result = await _configRepository.getSubscriptions();
      subscriptions.value = result;
    } catch (e) {
      errorMessage.value = 'Failed to load subscriptions: $e';
      print('Error fetching subscriptions: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> fetchSubscriptionHistory() async {
    isLoading.value = true;
    errorMessage.value = '';
    
    try {
      final result = await _configRepository.getSubscriptionHistory();
      subscriptionHistory.value = result;
    } catch (e) {
      errorMessage.value = 'Failed to load subscription history: $e';
      print('Error fetching subscription history: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> getSubscription(int id) async {
    isLoading.value = true;
    errorMessage.value = '';
    
    try {
      final result = await _configRepository.getSubscription(id);
      selectedSubscription.value = result;
    } catch (e) {
      errorMessage.value = 'Failed to load subscription details: $e';
      print('Error fetching subscription: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> downloadInvoice(int id) async {
    isLoading.value = true;
    errorMessage.value = '';
    
    try {
      // Show loading indicator
      Get.dialog(
        const Center(
          child: Card(
            child: Padding(
              padding: EdgeInsets.all(16.0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text('Téléchargement de la facture...'),
                ],
              ),
            ),
          ),
        ),
        barrierDismissible: false,
      );
      
      final pdfData = await _configRepository.downloadInvoice(id);
      
      // Close loading dialog
      Get.back();
      
      if (pdfData != null) {
        // Get the subscription details to create a meaningful filename
        final subscription = await _configRepository.getSubscription(id);
        String fileName = 'facture';
        
        if (subscription != null && subscription.subscription != null) {
          final sub = subscription.subscription!;
          final projectName = sub.project?.name?.replaceAll(' ', '_') ?? 'projet';
          final month = sub.month != null ? DateFormat('MMMM', 'fr_FR').format(DateTime(DateTime.now().year, sub.month!)) : 'mois';
          final year = sub.year ?? DateTime.now().year;
          
          fileName = 'facture_${projectName}_${month}_$year';
        }
        
        // Handle download based on platform
        if (kIsWeb) {
          // Web platform: Use HTML download
          _downloadFileForWeb(pdfData, '$fileName.pdf');
          
          Get.snackbar(
            'Succès'.tr,
            'Facture téléchargée avec succès'.tr,
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: Colors.green.shade100,
            colorText: Colors.green.shade800,
            duration: const Duration(seconds: 3),
          );
        } else {
          // Mobile platform: Save to file and open
          final directory = await getTemporaryDirectory();
          final filePath = '${directory.path}/$fileName.pdf';
          
          // Write the PDF data to a file
          final file = File(filePath);
          await file.writeAsBytes(pdfData);
          
          // Open the PDF file
          final Uri uri = Uri.file(filePath);
          if (await canLaunchUrl(uri)) {
            await launchUrl(uri, mode: LaunchMode.externalApplication);
            
            Get.snackbar(
              'Succès'.tr,
              'Facture téléchargée avec succès'.tr,
              snackPosition: SnackPosition.BOTTOM,
              backgroundColor: Colors.green.shade100,
              colorText: Colors.green.shade800,
              duration: const Duration(seconds: 3),
            );
          } else {
            errorMessage.value = 'Could not open PDF file';
            Get.snackbar(
              'Erreur'.tr,
              'Impossible d\'ouvrir la facture'.tr,
              snackPosition: SnackPosition.BOTTOM,
              backgroundColor: Colors.red.shade100,
              colorText: Colors.red.shade800,
              duration: const Duration(seconds: 3),
            );
          }
        }
      } else {
        errorMessage.value = 'Invoice data is empty or null';
        Get.snackbar(
          'Erreur'.tr,
          'Facture non disponible'.tr,
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red.shade100,
          colorText: Colors.red.shade800,
          duration: const Duration(seconds: 3),
        );
      }
    } catch (e) {
      // Close loading dialog if it's still open
      if (Get.isDialogOpen ?? false) {
        Get.back();
      }
      
      errorMessage.value = 'Failed to download invoice: $e';
      print('Error downloading invoice: $e');
      Get.snackbar(
        'Erreur'.tr,
        'Échec du téléchargement de la facture'.tr,
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.shade100,
        colorText: Colors.red.shade800,
        duration: const Duration(seconds: 3),
      );
    } finally {
      isLoading.value = false;
    }
  }
  
  // Helper method for web platform to download files
  void _downloadFileForWeb(Uint8List bytes, String fileName) {
    // Create a blob from bytes
    final blob = html.Blob([bytes]);
    
    // Create a URL for the blob
    final url = html.Url.createObjectUrlFromBlob(blob);
    
    // Create an anchor element with download attribute
    final anchor = html.AnchorElement(href: url)
      ..setAttribute('download', fileName)
      ..style.display = 'none';
    
    // Add to document body
    html.document.body?.children.add(anchor);
    
    // Trigger download
    anchor.click();
    
    // Clean up
    html.document.body?.children.remove(anchor);
    html.Url.revokeObjectUrl(url);
  }
}
