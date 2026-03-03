import 'dart:io';
import 'package:constructionflutter/app/core/helpers/helpers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';

import '../../config/app_colors.dart';
import '../../config/app_images.dart';
import '../../config/app_raduis.dart';
import '../../config/app_text_styles.dart';

class CustomFileListView extends StatelessWidget {
  final RxList<XFile> files;

  const CustomFileListView({
    required this.files,
    super.key,
  });

  @override
  Widget build(BuildContext context) => Obx(() {
    final List<XFile> filesCopy = List.from(files);

    return Container(
      constraints: const BoxConstraints(maxHeight: 400.0),
      child: ListView.separated(
        shrinkWrap: true,
        itemCount: filesCopy.length,
        itemBuilder: (context, index) {
          final file = filesCopy[index];
          return _fileWidget(context, file, index);
        },
        separatorBuilder: (BuildContext context, int index) =>
        const SizedBox(height: 8),
      ),
    );
  });

  Widget _fileWidget(BuildContext context, XFile file, int index) {
    final isImage = _isImageFile(file.path);

    return Container(
      height: 65,
      width: MediaQuery.of(context).size.width,
      decoration: BoxDecoration(
        color: AppColors.greyCard,
        borderRadius: BorderRadius.circular(AppBorderRadius.medium),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.only(left: 15),
        title: Text(
          'Fichier ${index + 1}: ${file.name.substring(0, 5)}...',
          style: AppTextStyles.userListWithCheckBoxStyle.copyWith(
            fontSize: 12,
          ),
        ),
        subtitle: FutureBuilder<String>(
          future: Helper.getFileSize(file.path, 0),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const SizedBox(
                height: 12,
                width: 12,
                child: CircularProgressIndicator(strokeWidth: 2),
              );
            } else if (snapshot.hasData) {
              return Text(
                snapshot.data ?? '',
                style: AppTextStyles.userListWithCheckBoxStyle.copyWith(
                  fontSize: 12,
                  color: AppColors.greyColor400,
                ),
              );
            } else {
              return const SizedBox();
            }
          },
        ),
        leading: isImage
            ? ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: Image.file(
            File(file.path),
            width: 40,
            height: 40,
            fit: BoxFit.cover,
          ),
        )
            : SvgPicture.asset(
          AppImages.galleryIcon,
          width: 20,
          height: 20,
        ),
        trailing: IconButton(
          icon: SvgPicture.asset(
            AppImages.deleteIcon,
            width: 20,
            height: 20,
          ),
          onPressed: () {
            files.removeAt(index);
          },
        ),
      ),
    );
  }

  bool _isImageFile(String path) {
    final extension = path.split('.').last.toLowerCase();
    return ['jpg', 'jpeg', 'png', 'gif', 'bmp', 'webp', 'heic'].contains(extension);
  }
}
