import 'package:dotted_border/dotted_border.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:image_picker/image_picker.dart';

import '../../config/config.dart';
import '../helpers/helpers.dart';

class UploadContainer extends StatelessWidget {
  final Widget? icon;
  final String text;
  final String? label;
  final bool isFileUpload;
  final BuildContext context;
  final Function(XFile) onPick;
  final VoidCallback? onTap;

  const UploadContainer({
    required this.text,
    required this.context,
    required this.onPick,
    super.key,
    this.icon,
    this.label,
    this.isFileUpload = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      if (label != null) ...[
        Text(
          label!,
          style: AppTextStyles.inputTextStyle.copyWith(
            color: AppColors.primaryColor,
          ),
        ),
        const SizedBox(height: 3),
      ],
      SizedBox(
        height: 30,
        width: MediaQuery.of(context).size.width - 32,
        child: InkWell(
          onTap: () async {
            if (onTap != null) {
              onTap!();
            } else {
              final XFile? file = isFileUpload
                  ? await Helper.getFileFromDevice()
                  : await _showUploadBottomSheet(context);
              if (file != null) {
                await onPick(file);
              }
            }
          },
          child: DottedBorder(
            padding: const EdgeInsets.all(5),
            radius: const Radius.circular(AppBorderRadius.large),
            color: AppColors.primaryColor,
            child: Center(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  icon ?? const Icon(
                    Icons.add,
                    size: 20,
                    color: AppColors.primaryColor,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    text,
                    style: AppTextStyles.uploadText,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    ],
  );

  Future<XFile?> _showUploadBottomSheet(BuildContext context) async => await showModalBottomSheet<XFile>(
      context: context,
      builder: (context) => UploadBottomSheet(onPick: onPick),
    );
}

class UploadBottomSheet extends StatelessWidget {
  final Function(XFile) onPick;

  const UploadBottomSheet({
    required this.onPick,
    super.key,
  });

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(20.0),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const HeaderUploadBottomSheet(),
        const SizedBox(height: 10),
        SelectOption(
          assetName: AppImages.cameraIcon,
          contextModal: context,
          text: 'Camera',
          onPick: onPick,
        ),
        SelectOption(
          assetName: AppImages.galleryIcon,
          contextModal: context,
          text: 'Gallery',
          onPick: onPick,
        ),
      ],
    ),
  );
}

class HeaderUploadBottomSheet extends StatelessWidget {
  const HeaderUploadBottomSheet({super.key});

  @override
  Widget build(BuildContext context) => Row(
    children: [
      InkWell(
        onTap: () => Navigator.of(context).maybePop(),
        child: SvgPicture.asset(
          AppImages.closeIcon,
          width: 24,
          height: 24,
          color: AppColors.primaryColor,
        ),
      ),
      Expanded(
        child: Center(
          child: Text(
            'Mode de capture',
            style: AppTextStyles.uploadText.copyWith(
              fontSize: 16,
              color: Colors.black,
            ),
          ),
        ),
      ),
    ],
  );
}

class SelectOption extends StatelessWidget {
  final String assetName;
  final String text;
  final Function(XFile) onPick;
  final BuildContext contextModal;

  const SelectOption({
    required this.assetName,
    required this.text,
    required this.onPick,
    required this.contextModal,
    super.key,
  });

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: () async {
      XFile? file;
      try {
        if (text == 'Camera') {
          file = await Helper.getImageFromCamera();
        } else if (text == 'Gallery') {
          file = await Helper.getImageFromGallery();
        }
        if (file != null) {
          await onPick(file);
          await Future.delayed(const Duration(seconds: 2));
          if (contextModal.mounted) {
            Navigator.of(contextModal).maybePop();
          }
        }
      } catch (e) {
        // You can handle any errors here
        print("Error picking file: $e");
      }
    },
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 16.0),
      child: Row(
        children: [
          SvgPicture.asset(
            assetName,
            width: 24,
            height: 24,
            color: AppColors.primaryColor,
          ),
          const SizedBox(width: 16),
          Text(text),
        ],
      ),
    ),
  );
}
