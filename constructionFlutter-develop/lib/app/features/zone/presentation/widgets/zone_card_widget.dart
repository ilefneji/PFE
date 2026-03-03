import 'package:constructionflutter/app/features/zone/presentation/manager/controllers/zone_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';

import '../../../../config/config.dart';
import '../../../reserves/presentation/manager/controllers/reserve_controller.dart';
import '../../data/models/zone_model.dart';
import 'package:path/path.dart' as p;

class ZoneCardWidget extends StatefulWidget {
  ZoneModel zoneModel;

  ZoneCardWidget({required this.zoneModel, super.key});

  @override
  State<ZoneCardWidget> createState() => _ZoneCardWidgetState();
}

class _ZoneCardWidgetState extends State<ZoneCardWidget> {
  @override
  Widget build(BuildContext context) => InkWell(
        onLongPress: () async {
          final String? filePath = widget.zoneModel?.fileZone?.path;

          if (filePath != null) {
            final fileExt = p.extension(filePath).toLowerCase();
            if (fileExt == '.pdf') {
              final int? fileId = widget.zoneModel.fileId;
              final fullPath = '${BaseUrlConfig.getBaseUrl}/$filePath';
              Get.find<ReserveController>().pdfPath.value = fullPath;
              Get.find<ReserveController>().selectedFileId = fileId;
              Get.back();
            } else {
              Get.snackbar('Format non supporté',
                  'Veuillez sélectionner un fichier PDF');
            }
          }
        },
        child: DecoratedBox(
          decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppBorderRadius.medium),
              color: AppColors.greyCard),
          child: Padding(
            padding: const EdgeInsets.only(left: 15, top: 10, bottom: 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [_buildProjectRow(context), _bodyWidget()],
            ),
          ),
        ),
      );

  Widget _buildProjectRow(BuildContext context) => Stack(
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  widget.zoneModel.name ?? ' ',
                  style: AppTextStyles.cardStyle,
                ),
              ),
            ],
          ),
          Positioned(
            top: -10,
            right: -3,
            child: IconButton(
              icon: SvgPicture.asset(
                AppImages.moreIcon,
                height: 20,
                width: 20,
              ),
              onPressed: () {
                _showOptionsMenu(context);
              },
            ),
          ),
        ],
      );

  Widget _bodyWidget() => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(
            height: 10,
          ),
          Text(
            widget.zoneModel.description ?? ' ',
            style: AppTextStyles.activityCardStyle,
          ),
          const SizedBox(
            height: 5,
          ),
        ],
      );

  void _showOptionsMenu(BuildContext context) {
    final RenderBox button = context.findRenderObject() as RenderBox;
    final RenderBox overlay = Overlay.of(context).context.findRenderObject() as RenderBox;
    final RelativeRect position = RelativeRect.fromRect(
      Rect.fromPoints(
        button.localToGlobal(Offset.zero, ancestor: overlay),
        button.localToGlobal(button.size.bottomRight(Offset.zero), ancestor: overlay),
      ),
      Offset.zero & overlay.size,
    );

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(16),
            topRight: Radius.circular(16),
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              margin: const EdgeInsets.only(top: 8),
              height: 4,
              width: 40,
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Text(
                widget.zoneModel.name ?? 'Options',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
            ),
            const Divider(height: 1),
            _buildOptionItem(
              icon: Icons.download,
              iconColor: AppColors.primaryColor,
              label: 'Télécharger',
              onTap: () {
                Navigator.pop(context);
                Get.find<ZoneController>().downloadZoneFile(widget.zoneModel.fileZone?.path ?? '');
              },
            ),
            _buildOptionItem(
              icon: Icons.visibility,
              iconColor: AppColors.primaryColor,
              label: 'Afficher',
              onTap: () {
                Navigator.pop(context);
                Get.find<ZoneController>().viewZoneFile(widget.zoneModel.fileZone?.path ?? '');
              },
            ),
            _buildOptionItem(
              icon: Icons.delete,
              iconColor: Colors.red,
              label: 'Supprimer',
              onTap: () {
                Navigator.pop(context);
                Get.find<ZoneController>().deleteZone(context, widget.zoneModel.id ?? 0);
              },
              isLast: true,
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
  
  Widget _buildOptionItem({
    required IconData icon,
    required Color iconColor,
    required String label,
    required VoidCallback onTap,
    bool isLast = false,
  }) => InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: iconColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                icon,
                color: iconColor,
                size: 24,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                label,
                style: AppTextStyles.cardStyle.copyWith(
                fontSize: 16,
                fontWeight: FontWeight.w500,
                color: isLast && iconColor == Colors.red ? Colors.red : Colors.black87,                ),
              ),
            ),
          ],
        ),
      ),
    );
}
