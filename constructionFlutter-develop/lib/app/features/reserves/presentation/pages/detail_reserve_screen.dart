import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_image_slideshow/flutter_image_slideshow.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../../../../config/app_colors.dart';
import '../../../../config/app_raduis.dart';
import '../../../../config/app_text_styles.dart';
import '../../../../config/base_url_config.dart';
import '../../../../core/widgets/custom_appbar.dart';
import '../../../../core/widgets/custom_drawer.dart';
import '../../../../core/widgets/custom_loading_widget.dart';
import '../../../../core/widgets/empty_data_widget.dart';
import '../../../../core/widgets/scroll_menu.dart';
import '../../../events/data/models/event_model.dart';
import '../../data/models/reserve_model.dart';
import '../manager/controllers/reserve_controller.dart';
import '../widgets/reserve_card_widget.dart';
import '../widgets/web_pdf_viewer.dart';

class ReserveDetailScreen extends StatelessWidget {
  const ReserveDetailScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final ReserveController controller = Get.find<ReserveController>();

    final Map<String, dynamic> args = Get.arguments ?? {};
    final ReserveModel reserveModel = args['reserveModel'];

    final GlobalKey<ScaffoldState> scaffoldKey = GlobalKey<ScaffoldState>();
    return Scaffold(
      key: scaffoldKey,
      appBar: CustomAppBar(
        isMainMenu: true,
        scaffoldKey: scaffoldKey,
        title: reserveModel.nom ?? 'Reserve', // Use null-aware operator here
      ),
      backgroundColor: Colors.white,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildMenu(controller, reserveModel),
          // Ensure projectModel is not null
          _buildSelectedScreen(controller,context, reserveModel),
        ],
      ),
    );
  }

  Widget _buildMenu(ReserveController controller, ReserveModel reserveModel) =>
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          MenuScrollWidget(
            menuItems: const [
              'Détail',
              'Zone',
            ],
            onItemSelected: (selectedIndex) {
              controller.selectedItem.value = selectedIndex;
            },
          ),
        ],
      );

  Widget _buildSelectedScreen(
          ReserveController controller,BuildContext context, ReserveModel reserveModel) =>
      Obx(() {
        switch (controller.selectedItem.value) {
          case 0:
            return _buildDetailsWidget(context,reserveModel);
          case 1:
            return Expanded(
              child: SizedBox.expand(

                child: WebPDFViewer(
                  initialMarkers: reserveModel.markers,
                  pdfUrl:
                      '${BaseUrlConfig.getBaseUrl}/${reserveModel.filePlan?.path ?? ''}',
                  showAppBar: false,
                  enableMarkerEditing: false,

                ),
              ),
            );

          default:
            return const SizedBox.shrink(); // Handle default case
        }
      });
}

Widget _buildDetailsWidget(BuildContext context, ReserveModel reserveModel) => Expanded(
  child: SingleChildScrollView(
    physics: const BouncingScrollPhysics(),
    child: Column(
      children: [
        _sliderImage(context, reserveModel),
        const SizedBox(height: 12),
        _detailWidget(context, reserveModel),
        const SizedBox(height: 24), // Add some bottom padding for scrolling
      ],
    ),
  ),
);
Widget _sliderImage(BuildContext context, ReserveModel reserveModel) => Padding(
  padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
  child: Container(
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      boxShadow: [
        BoxShadow(
          color: AppColors.grey300.withOpacity(0.5),
          blurRadius: 10,
          offset: const Offset(0, 4),
        ),
      ],
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: Row(
            children: [
              const Icon(
                Icons.photo_library_rounded,
                color: AppColors.primaryColor,
                size: 20,
              ),
              const SizedBox(width: 8),
              Text(
                "Images",
                style: AppTextStyles.detailProjectStyle.copyWith(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const Spacer(),
              if (reserveModel.imagesPath?.isNotEmpty == true)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.primaryColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    "${reserveModel.imagesPath!.length} photo${reserveModel.imagesPath!.length > 1 ? 's' : ''}",
                    style: AppTextStyles.reserveCardStyle.copyWith(
                      color: AppColors.primaryColor,
                      fontWeight: FontWeight.w500,
                      fontSize: 12,
                    ),
                  ),
                ),
            ],
          ),
        ),
        const Divider(height: 1),
        Stack(
          children: [
            ClipRRect(
              borderRadius: const BorderRadius.only(
                bottomLeft: Radius.circular(16),
                bottomRight: Radius.circular(16),
              ),
              child: ImageSlideshow(
                height: MediaQuery.of(context).size.height * 0.3,
                initialPage: 0,
                indicatorColor: AppColors.primaryColor,
                indicatorBackgroundColor: Colors.white.withOpacity(0.5),
                indicatorRadius: 4,
                autoPlayInterval: 0,
                isLoop: true,
                onPageChanged: (value) {},
                children: reserveModel.imagesPath?.isNotEmpty == true
                    ? reserveModel.imagesPath!.map((imagePath) => Stack(
                          fit: StackFit.expand,
                          children: [
                            Image.network(
                              '${BaseUrlConfig.getBaseUrl}/$imagePath',
                              fit: BoxFit.cover,
                              loadingBuilder: (context, child, loadingProgress) {
                                if (loadingProgress == null) return child;
                                return Container(
                                  color: AppColors.grey200,
                                  child: Center(
                                    child: CircularProgressIndicator(
                                      value: loadingProgress.expectedTotalBytes != null
                                          ? loadingProgress.cumulativeBytesLoaded /
                                              loadingProgress.expectedTotalBytes!
                                          : null,
                                      valueColor: const AlwaysStoppedAnimation<Color>(
                                        AppColors.primaryColor,
                                      ),
                                    ),
                                  ),
                                );
                              },
                              errorBuilder: (context, error, stackTrace) => Container(
                                color: AppColors.grey200,
                                child: const Center(
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(
                                        Icons.error_outline,
                                        color: AppColors.danger,
                                        size: 32,
                                      ),
                                      SizedBox(height: 8),
                                      Text(
                                        "Erreur de chargement",
                                        style: TextStyle(
                                          color: AppColors.danger,
                                          fontSize: 14,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ],
                        )).toList()
                    : [
                        Container(
                          color: AppColors.grey200,
                          child: const Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.image_not_supported,
                                  color: AppColors.grey600,
                                  size: 48,
                                ),
                                SizedBox(height: 16),
                                Text(
                                  "Aucune image disponible",
                                  style: TextStyle(
                                    color: AppColors.grey700,
                                    fontSize: 16,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
              ),
            ),
            // Image counter badge
            if (reserveModel.imagesPath?.length != null &&
                reserveModel.imagesPath!.length > 1)
              Positioned(
                top: 16,
                right: 16,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.6),
                    borderRadius: BorderRadius.circular(AppBorderRadius.small),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.photo_library,
                        color: Colors.white,
                        size: 16,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        "${reserveModel.imagesPath!.length}",
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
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
);

Widget _detailWidget(BuildContext context, ReserveModel reserveModel) => Padding(
  padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
  child: Container(
    width: MediaQuery.of(context).size.width,
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      boxShadow: [
        BoxShadow(
          color: AppColors.grey300.withOpacity(0.5),
          blurRadius: 10,
          offset: const Offset(0, 4),
        ),
      ],
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: Row(
            children: [
              const Icon(
                Icons.info_outline_rounded,
                color: AppColors.primaryColor,
                size: 20,
              ),
              const SizedBox(width: 8),
              Text(
                "Détails",
                style: AppTextStyles.detailProjectStyle.copyWith(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
        const Divider(height: 1),
        Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildDataRow('Nom', reserveModel.nom ?? 'Non spécifié'),
              const SizedBox(height: 16),
              _buildDataRow('Description', reserveModel.declaration ?? 'Aucune description'),
              const SizedBox(height: 16),
              _buildDataPriorityRow('Priorité', reserveModel.priority ?? 'Non définie'),
              if (reserveModel.localisation != null) ...[  
                const SizedBox(height: 16),
                _buildDataRow('Localisation', reserveModel.localisation ?? 'Non spécifiée'),
              ],
            ],
          ),
        ),
      ],
    ),
  ),
);

Widget _buildDataRow(String label, String value, {bool underline = false}) => Column(
  crossAxisAlignment: CrossAxisAlignment.start,
  children: [
    Row(
      children: [
        Container(
          width: 4,
          height: 16,
          decoration: BoxDecoration(
            color: AppColors.primaryColor,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          label,
          style: AppTextStyles.detailProjectStyle.copyWith(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: AppColors.grey800,
          ),
        ),
      ],
    ),
    const SizedBox(height: 8),
    Padding(
      padding: const EdgeInsets.only(left: 12.0),
      child: Text(
        value,
        style: AppTextStyles.detailProjectStyle.copyWith(
          fontSize: 14,
          color: AppColors.grey700,
          fontWeight: FontWeight.w400,
          height: 1.4,
          decoration: underline ? TextDecoration.underline : null,
        ),
      ),
    ),
  ],
);
Widget _buildDataPriorityRow(String label, String priority, {bool underline = false}) => Column(
  crossAxisAlignment: CrossAxisAlignment.start,
  children: [
    Row(
      children: [
        Container(
          width: 4,
          height: 16,
          decoration: BoxDecoration(
            color: AppColors.primaryColor,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          label,
          style: AppTextStyles.detailProjectStyle.copyWith(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: AppColors.grey800,
          ),
        ),
      ],
    ),
    const SizedBox(height: 8),
    Padding(
      padding: const EdgeInsets.only(left: 12.0),
      child: _buildPriorityBadge(priority),
    ),
  ],
);

Widget _buildPriorityBadge(String priority) {
  final priorityLower = priority.toLowerCase();
  IconData priorityIcon;
  String tooltip;
  
  switch (priorityLower) {
    case 'urgent':
    case 'élevée':
    case 'eleve':
    case 'high':
      priorityIcon = Icons.priority_high;
      tooltip = 'Priorité élevée';
      break;
    case 'moyenne':
    case 'medium':
      priorityIcon = Icons.remove_circle_outline;
      tooltip = 'Priorité moyenne';
      break;
    case 'faible':
    case 'low':
      priorityIcon = Icons.arrow_downward;
      tooltip = 'Priorité faible';
      break;
    default:
      priorityIcon = Icons.help_outline;
      tooltip = 'Priorité non définie';
  }
  
  return Container(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
    decoration: BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          _getPriorityColor(priority),
          _getPriorityColor(priority).withOpacity(0.8),
        ],
      ),
      borderRadius: BorderRadius.circular(AppBorderRadius.small),
      boxShadow: [
        BoxShadow(
          color: _getPriorityColor(priority).withOpacity(0.3),
          blurRadius: 4,
          offset: const Offset(0, 2),
        ),
      ],
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          priorityIcon,
          color: Colors.white,
          size: 16,
        ),
        const SizedBox(width: 8),
        Text(
          priority,
          style: AppTextStyles.reserveCardStyle.copyWith(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
      ],
    ),
  );
}
Widget _buildRowDataRow(String label, List<TaskClass> tasks, {bool underline = false}) => Column(
  crossAxisAlignment: CrossAxisAlignment.start,
  children: [
    Row(
      children: [
        Container(
          width: 4,
          height: 16,
          decoration: BoxDecoration(
            color: AppColors.primaryColor,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          label,
          style: AppTextStyles.detailProjectStyle.copyWith(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: AppColors.grey800,
          ),
        ),
      ],
    ),
    const SizedBox(height: 8),
    Padding(
      padding: const EdgeInsets.only(left: 12.0),
      child: tasks.isEmpty
          ? Text(
              'Aucune tâche associée',
              style: AppTextStyles.detailProjectStyle.copyWith(
                fontSize: 14,
                color: AppColors.grey600,
                fontStyle: FontStyle.italic,
              ),
            )
          : Column(
              children: tasks.map((task) => Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: AppColors.grey100,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AppColors.grey300, width: 1),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.task_alt,
                      size: 16,
                      color: AppColors.primaryColor,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        task.name ?? 'Tâche sans nom',
                        style: AppTextStyles.detailProjectStyle.copyWith(
                          fontSize: 14,
                          color: AppColors.grey800,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    if (task.status != null) ...[  
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: _getStatusColor(task.status),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          task.status!,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              )).toList(),
            ),
    ),
  ],
);

Color _getStatusColor(String? status) {
  if (status == null) return AppColors.grey600;
  
  switch (status.toLowerCase()) {
    case 'completed':
    case 'terminé':
    case 'termine':
    case 'complété':
    case 'complete':
      return AppColors.success;
    case 'in progress':
    case 'en cours':
    case 'encours':
      return AppColors.warning;
    case 'not started':
    case 'non commencé':
    case 'non commence':
      return AppColors.grey600;
    case 'blocked':
    case 'bloqué':
    case 'bloque':
      return AppColors.danger;
    default:
      return AppColors.primaryColor;
  }
}
Color _getPriorityColor(String? priority) {
  switch (priority?.toLowerCase()) {
    case 'urgent':
    case 'élevée':
    case 'eleve':
    case 'high':
      return AppColors.danger;
    case 'moyenne':
    case 'medium':
      return AppColors.warning;
    case 'faible':
    case 'low':
      return AppColors.success;
    default:
      return AppColors.primaryColor;
  }
}
