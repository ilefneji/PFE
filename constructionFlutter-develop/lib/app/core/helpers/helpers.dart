import 'dart:io';
import 'dart:math';

import 'package:dio/dio.dart' as dioConnect;
import 'package:file_selector/file_selector.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:jiffy/jiffy.dart';
import 'package:syncfusion_flutter_datepicker/datepicker.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../config/config.dart';
import '../core.dart';

class Helper {
  Helper._();

  static String formatTime(TimeOfDay time) {
    final hours = time.hour.toString().padLeft(2, '0');
    final minutes = time.minute.toString().padLeft(2, '0');
    return '$hours:$minutes';
  }

  static String? getMonthName(int month) {
    const monthNames = [
      'Janvier',
      'Février',
      'Mars',
      'Avril',
      'Mai',
      'Juin',
      'Juillet',
      'Août',
      'Septembre',
      'Octobre',
      'Novembre',
      'Décembre'
    ];
    return (month > 0 && month <= 12) ? monthNames[month - 1] : null;
  }

  static void openCalendarPicker(
      BuildContext context, Function(Object?) onSubmit,
      {DateTime? date}) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(9.0))),
        backgroundColor: Colors.white,
        elevation: 10,
        actionsPadding: EdgeInsets.zero,
        buttonPadding: EdgeInsets.zero,
        contentPadding: const EdgeInsets.fromLTRB(27, 27, 27, 9),
        content: Material(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(9.0)),
          child: SizedBox(
            width: 300,
            height: 300,
            child: SfDateRangePicker(
              controller: DateRangePickerController(),
              initialSelectedDate: date ?? DateTime.now(),
              initialDisplayDate: date ?? DateTime.now(),
              selectionColor: AppColors.primaryColor,
              endRangeSelectionColor: const Color(0xFF031926),
              startRangeSelectionColor: const Color(0xFF031926),
              todayHighlightColor: const Color(0xFF031926),
              showActionButtons: true,
              showNavigationArrow: true,
              headerStyle: const DateRangePickerHeaderStyle(
                  textStyle: TextStyle(color: Color(0xFF031926))),
              selectionTextStyle: const TextStyle(color: Colors.white),
              backgroundColor: Colors.white,
              cancelText: 'Cancel',
              confirmText: 'Confirm',
              onCancel: () => Navigator.of(context, rootNavigator: true).pop(),
              onSubmit: (e) {
                onSubmit.call(e);
                Navigator.of(context, rootNavigator: true).pop();
              },
            ),
          ),
        ),
      ),
    );
  }

  static String calculateDuration(String? startTimeText, String? endTimeText) {
    if (startTimeText != null &&
        startTimeText.isNotEmpty &&
        endTimeText != null &&
        endTimeText.isNotEmpty) {
      try {
        final startTime = DateFormat('HH:mm').parse(startTimeText);
        final endTime = DateFormat('HH:mm').parse(endTimeText);
        final difference = endTime.difference(startTime);

        final hours = difference.inHours;
        final minutes = difference.inMinutes % 60;

        return '${hours}h ${minutes}m';
      } catch (e) {
        return 'Invalide';
      }
    } else {
      return '';
    }
  }

  static String formatDateEvent(DateTime date) {
    final DateFormat formatter = DateFormat('EEE dd MMMM yyyy', 'fr_FR');
    final String formattedDate = formatter.format(date);

    return toBeginningOfSentenceCase(formattedDate) ?? formattedDate;
  }

  static Future<String> getFileSize(String filepath, int decimals) async {
    final file = File(filepath);
    final int bytes = await file.length();
    if (bytes <= 0) return '0 B';
    const suffixes = ['B', 'KB', 'MB', 'GB', 'TB', 'PB', 'EB', 'ZB', 'YB'];
    final i = (log(bytes) / log(1024)).floor();
    return '${(bytes / pow(1024, i)).toStringAsFixed(decimals)} ${suffixes[i]}';
  }

  static Future<String> getFileSizeFromXFile(XFile file, int decimals) async {
    final int bytes = await file.length(); // Get the file size in bytes
    if (bytes <= 0) return '0 B';
    const suffixes = ['B', 'KB', 'MB', 'GB', 'TB', 'PB', 'EB', 'ZB', 'YB'];
    final i = (log(bytes) / log(1024)).floor();
    return '${(bytes / pow(1024, i)).toStringAsFixed(decimals)} ${suffixes[i]}';
  }

  static Future<XFile?> getImageFromCamera() async {
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(source: ImageSource.camera);
    return image;
  }

  static Future<XFile?> getImageFromGallery() async {
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(source: ImageSource.gallery);
    return image;
  }

  static Future<XFile?> getFileFromDevice() async {
    try {
      // Open the file picker dialog and allow the user to select a file
      final XTypeGroup typeGroup = XTypeGroup(
        label: 'documents',
        extensions: ['*'], // Pick all file types
      );

      // Show file picker dialog
      final XFile? result = await openFile(acceptedTypeGroups: [typeGroup]);

      if (result != null) {
        return result; // Return the selected file
      } else {
        print('No file selected');
      }
    } catch (e) {
      print('Error picking file: $e');
    }
    return null;
  }

  static String formatWithPeriods(String value) {
    final valueWithoutPeriods = value.replaceAll('.', '');
    final intValue = int.tryParse(valueWithoutPeriods) ?? 0;
    final formattedValue = NumberFormat('#,###', 'en_US').format(intValue);
    return formattedValue.replaceAll(',', '.'); // Replace commas with periods
  }

  static DateTime addDurationToDateTime(
          DateTime dateStart, int days, int months, int years) =>
      Jiffy.parseFromDateTime(dateStart)
          .add(days: days, months: months, years: years)
          .dateTime;

  static String formatDate(DateTime date, {String format = 'yyyy-MM-dd'}) =>
      DateFormat(format).format(date);

  static int stringToInt(String stringValue) =>
      int.tryParse(stringValue.replaceAll('.', '')) ?? 0;

  static void showNotification(String message) {
    Get.defaultDialog(
      title: 'Alert',
      content: Text(message),
      confirm: TextButton(
        onPressed: () {
          Get.back(); // Close the dialog
        },
        child: const Text('OK'),
      ),
    );
  }

  static void showSnackBar(
      String message, BuildContext context, SnackBarType type) {
    // Hide any currently showing snackbar first
    ScaffoldMessenger.of(context).hideCurrentSnackBar();

    Color backgroundColor;
    Color iconColor;
    IconData icon;
    bool hasBorder;
    switch (type) {
      case SnackBarType.error:
        backgroundColor = AppColors.danger;
        iconColor = AppColors.white;
        icon = Icons.error;
        hasBorder = false;
        break;
      case SnackBarType.success:
        icon = Icons.done;
        backgroundColor = const Color(0xFF27272A).withOpacity(0.80);
        iconColor = AppColors.success;
        hasBorder = true;

        break;
      case SnackBarType.info:
        backgroundColor = const Color(0xFF27272A).withOpacity(0.80);
        iconColor = Colors.blue;
        icon = Icons.error_outline_rounded;
        hasBorder = false;

        break;
      case SnackBarType.warning:
        backgroundColor = const Color(0xFF27272A).withOpacity(0.80);
        iconColor = AppColors.warning;
        icon = Icons.warning_amber_rounded;
        hasBorder = false;

        break;
      default:
        backgroundColor = const Color(0xFF27272A).withOpacity(0.80);
        iconColor = Colors.white;
        icon = Icons.ice_skating;
        hasBorder = false;

        break;
    }

    final SnackBar snackBar = SnackBar(
      padding: const EdgeInsets.only(left: 10, top: 8, bottom: 8),
      elevation: 0,
      content: Row(
        children: [
          hasBorder
              ? Container(
                  width: 18, // Adjust size of circle
                  height: 18, // Adjust size of circle
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.success, width: 2),
                  ),
                  child: Center(
                    child: Icon(
                      icon,
                      color: iconColor, // Color of icon
                      size: 11,
                    ),
                  ),
                )
              : Icon(
                  icon,
                  color: iconColor, // Color of icon
                  size: 14,
                ),
          const SizedBox(width: 7), // Add some space between the icon and text
          Expanded(
            child: Text(
              message,
              style: AppTextStyles.appBarStyle
                  .copyWith(color: Colors.white, fontSize: 10, height: 1.2),
              overflow: TextOverflow.visible,
            ),
          ),
        ],
      ),
      behavior: SnackBarBehavior.floating,
      backgroundColor: backgroundColor,
    );

    ScaffoldMessenger.of(context).showSnackBar(snackBar);
  }

  static String? extractColorValue(String colorString) {
    final RegExp regExp = RegExp(r'(?<=0xff)[a-fA-F0-9]+');
    final RegExpMatch? match = regExp.firstMatch(colorString);
    if (match != null) {
      return match.group(0);
    }
    return null;
  }

  static Color hexToColor(String code) {
    /// When use string not color return default color
    try {
      return Color(int.parse(code, radix: 16) + 0xFF000000);
    } catch (e) {
      return AppColors.primaryColor;
    }
  }

  static String? textToIsoFormat(String textDate) {
    try {
      final DateTime dateTime = DateTime.parse(textDate);
      String isoDate = dateTime.toIso8601String();
      isoDate += 'Z'; // Append 'Z' to indicate UTC timezone
      return isoDate;
    } catch (e) {
      return null;
    }
  }

  static Future<Map<String, dynamic>> uploadFile(XFile file) async {
    final dioConnect.Dio dio = dioConnect.Dio();

    try {
      final dioConnect.FormData formData = dioConnect.FormData.fromMap({
        'file': await dioConnect.MultipartFile.fromFile(file.path,
            filename: file.name),
      });
      final dioConnect.Options options = dioConnect.Options(
        headers: {
          HttpHeaders.authorizationHeader:
              'Bearer ${injector<HiveHelper>().getToken()}',
        },
        validateStatus: (_) => true,
      );

      final dioConnect.Response response = await dio.post(
        '${BaseUrlConfig.getBaseUrl}/files/upload',
        data: formData,
        options: options,
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = response.data['data'];
        final int fileId = responseData['id'];
        final String filePath = responseData['path'];
        return {'fileId': fileId, 'filePath': filePath};
      } else {
        return {
          'fileId': 0,
          'filePath': ''
        }; // Return default values on failure
      }
    } catch (e) {
      print('Error uploading file: $e');
      return {'fileId': 0, 'filePath': ''}; // Return default values on error
    }
  }

  static Future<void> openGoogleMap(String? latitude, String? longitude) async {
    try {
      if (latitude == null ||
          longitude == null ||
          latitude.isEmpty ||
          longitude.isEmpty) {
        throw 'Coordonnées invalides';
      }

      final double lat = double.parse(latitude);
      final double lng = double.parse(longitude);

      String url;
      if (Platform.isAndroid) {
        // Try Google Maps app first on Android
        url = 'google.navigation:q=$lat,$lng';
        final uri = Uri.parse(url);
        if (await canLaunchUrl(uri)) {
          await launchUrl(uri);
          return;
        }

        // Fallback to Android Maps
        url = 'geo:$lat,$lng?q=$lat,$lng';
        final geoUri = Uri.parse(url);
        if (await canLaunchUrl(geoUri)) {
          await launchUrl(geoUri);
          return;
        }
      } else if (Platform.isIOS) {
        // Try Apple Maps on iOS
        url = 'maps://?ll=$lat,$lng';
        final uri = Uri.parse(url);
        if (await canLaunchUrl(uri)) {
          await launchUrl(uri);
          return;
        }

        // Try Google Maps app on iOS
        url = 'comgooglemaps://?q=$lat,$lng';
        final googleUri = Uri.parse(url);
        if (await canLaunchUrl(googleUri)) {
          await launchUrl(googleUri);
          return;
        }
      }

      // Final fallback - open in browser
      final webUrl = Uri.parse(
        'https://www.google.com/maps/dir/?api=1&destination=$lat,$lng',
      );

      if (!await launchUrl(
        webUrl,
        mode: LaunchMode.externalApplication,
      )) {
        throw 'Impossible d\'ouvrir la carte. Veuillez installer Google Maps ou un navigateur web.';
      }
    } catch (e) {
      debugPrint('Erreur lors de l\'ouverture de la carte: $e');
      if (e is String) {
        throw e;
      }
      throw 'Impossible d\'ouvrir la carte. Veuillez vérifier votre connexion internet.';
    }
  }

  static void showDeleteConfirmationDialog(
      BuildContext context, VoidCallback onConfirm) {
    showDialog(
      context: context,
      barrierDismissible: true,
      barrierColor: Colors.black.withOpacity(0.7),
      builder: (BuildContext context) => Dialog(
        elevation: 0,
        backgroundColor: Colors.transparent,
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Colors.white.withOpacity(0.95),
                Colors.grey.shade50.withOpacity(0.95),
              ],
            ),
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 20,
                spreadRadius: 5,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: IntrinsicHeight(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header with icon
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.red.shade100,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        Icons.warning_amber_outlined,
                        color: Colors.red.shade600,
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Text(
                        'Confirmation',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.red.shade700,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                // Message
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.red.shade50.withOpacity(0.5),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: Colors.red.shade200.withOpacity(0.3),
                      width: 1,
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.info_outline,
                        color: Colors.red.shade600,
                        size: 20,
                      ),
                      const SizedBox(width: 12),
                      const Expanded(
                        child: Text(
                          'Êtes-vous sûr de vouloir supprimer cet élément ?',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 24),

                // Action buttons
                Row(
                  children: [
                    Expanded(
                      child: TextButton(
                        onPressed: () => Navigator.of(context).pop(),
                        style: TextButton.styleFrom(
                          foregroundColor: Colors.grey.shade600,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.close, size: 20),
                            SizedBox(width: 8),
                            Text(
                              'Annuler',
                              style: TextStyle(fontWeight: FontWeight.w600),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () {
                          onConfirm();
                          Navigator.of(context).pop();
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.red.shade600,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          elevation: 2,
                        ),
                        child: const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.delete_outline, size: 20),
                            SizedBox(width: 8),
                            Text(
                              'Supprimer',
                              style: TextStyle(fontWeight: FontWeight.w600),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  static void updatePopUp({
    required BuildContext context,
    required String actualName,
    required String label, // "folder" or "file"
    required RxBool isLoading, // "folder" or "file"
    required Future<void> Function(String updatedName)
        onUpdate, // Async callback
  }) {
    final TextEditingController controller =
        TextEditingController(text: actualName);

    showDialog(
      context: context,
      barrierDismissible: true,
      // Allow the dialog to be dismissed by tapping outside
      builder: (BuildContext context) => Dialog(
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(
              AppBorderRadius.small), // Adjust the radius as needed
        ),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: IntrinsicHeight(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Input Field
                CustomInputField(
                  label: label,
                  controller: controller,
                  onChanged: (val) {
                    controller.text = val ?? '';
                  },
                ),
                const SizedBox(height: 15),
                // Update Button
                CustomButton(
                  isLoading: isLoading,
                  onPressed: () async {
                    await onUpdate(controller.text); // Call the update callback
                    Navigator.of(context).pop(); // Close the dialog
                  },
                  title: 'Modifier',
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  static void showPermissionAlert(String message) {
    Get.dialog(
      Dialog(
        backgroundColor: Colors.transparent,
        elevation: 0,
        insetPadding: const EdgeInsets.symmetric(horizontal: 20),
        child: Container(
          width: Get.width * 0.85,
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 20,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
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
                child: const Icon(
                  Icons.lock_outline_rounded,
                  color: AppColors.primaryColor,
                  size: 45,
                ),
              ),
              const SizedBox(height: 22),

              // Title with enhanced styling
              Text(
                'Accès refusé',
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

              // Enhanced button
              CustomButton(
                onPressed: () {
                  Get.back();
                },
                title: 'Compris',
                height: 50,
              )
            ],
          ),
        ),
      ),
      barrierDismissible: false,
    );
  }
}
