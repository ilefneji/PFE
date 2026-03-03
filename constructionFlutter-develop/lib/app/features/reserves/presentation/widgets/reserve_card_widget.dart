import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_image_slideshow/flutter_image_slideshow.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import '../../../../config/config.dart';
import '../../../../core/routes/app_routes.dart';
import '../../data/models/reserve_model.dart';

class ReserveCardWidget extends StatefulWidget {
  const ReserveCardWidget({
    required this.reserveModel, 
    super.key,
  });

  final ReserveModel reserveModel;

  @override
  State<ReserveCardWidget> createState() => _ReserveCardWidgetState();
}

class _ReserveCardWidgetState extends State<ReserveCardWidget> with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;
  
  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 200),
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: 0.98).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );
  }
  
  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _animationController,
    builder: (context, child) => Transform.scale(
      scale: _scaleAnimation.value,
      child: GestureDetector(
        onTapDown: (_) {
          _animationController.forward();
          HapticFeedback.lightImpact();
        },
        onTapUp: (_) {
          _animationController.reverse();
          Get.toNamed(
            AppRoutes.RESERVE_DETAIL,
            arguments: {'reserveModel': widget.reserveModel},
          );
        },
        onTapCancel: () {
          _animationController.reverse();
        },
        child: Container(
          height: MediaQuery.of(context).size.height * 0.40,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppBorderRadius.medium),
            color: AppColors.white,
            boxShadow: [
              BoxShadow(
                color: AppColors.grey300.withOpacity(0.5),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(AppBorderRadius.medium),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHeader(),
                _sliderImage(context),
                _bodyWidget(),
              ],
            ),
          ),
        ),
      ),
    ),
  );

  Widget _buildHeader() => Container(
    padding: const EdgeInsets.fromLTRB(16, 3, 16, 2),
    decoration: BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          AppColors.white,
          AppColors.grey100.withOpacity(0.5),
        ],
      ),
    ),
    child: Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                widget.reserveModel.nom ?? 'Sans nom',
                style: AppTextStyles.cardStyle.copyWith(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  const Icon(
                    Icons.location_on_outlined,
                    size: 14,
                    color: AppColors.grey600,
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      widget.reserveModel.localisation ?? 'Emplacement non spécifié',
                      style: AppTextStyles.reserveCardStyle.copyWith(
                        color: AppColors.grey600,
                        fontSize: 12,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        _buildPriorityBadge(),
      ],
    ),
  );

  Widget _sliderImage(BuildContext context) => Stack(
    children: [
      ClipRRect(
        child: ImageSlideshow(
          height: MediaQuery.of(context).size.height * 0.25,
          initialPage: 0,
          indicatorColor: AppColors.primaryColor,
          indicatorBackgroundColor: Colors.white.withOpacity(0.5),
          indicatorRadius: 4,
          autoPlayInterval: 0,
          isLoop: true,
          onPageChanged: (value) {},
          children: widget.reserveModel.imagesPath?.isNotEmpty == true
              ? widget.reserveModel.imagesPath!.map((imagePath) => Stack(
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
                            child: Icon(
                              Icons.error_outline,
                              color: AppColors.danger,
                              size: 32,
                            ),
                          ),
                        ),
                      ),
                      // Subtle gradient overlay for better text visibility
                      Positioned(
                        bottom: 0,
                        left: 0,
                        right: 0,
                        height: 60,
                        child: Container(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.bottomCenter,
                              end: Alignment.topCenter,
                              colors: [
                                Colors.black.withOpacity(0.4),
                                Colors.transparent,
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
                            size: 32,
                          ),
                          SizedBox(height: 8),
                          Text(
                            "Aucune image disponible",
                            style: TextStyle(
                              color: AppColors.grey600,
                              fontSize: 12,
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
      if (widget.reserveModel.imagesPath?.length != null &&
          widget.reserveModel.imagesPath!.length > 1)
        Positioned(
          top: 8,
          right: 8,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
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
                  size: 14,
                ),
                const SizedBox(width: 4),
                Text(
                  "${widget.reserveModel.imagesPath!.length}",
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ),
    ],
  );

  Widget _bodyWidget() => Padding(
    padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(
              Icons.description_outlined,
              size: 16,
              color: AppColors.grey700,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                widget.reserveModel.declaration ?? "Aucune déclaration",
                style: AppTextStyles.reserveCardStyle.copyWith(
                  fontSize: 13,
                  color: AppColors.grey800,
                  height: 1.3,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            if (widget.reserveModel.markers?.isNotEmpty == true)
              Row(
                children: [
                  const Icon(
                    Icons.place,
                    size: 16,
                    color: AppColors.primaryColor,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    "${widget.reserveModel.markers!.length} marqueur${widget.reserveModel.markers!.length > 1 ? 's' : ''}",
                    style: AppTextStyles.reserveCardStyle.copyWith(
                      fontSize: 12,
                      color: AppColors.primaryColor,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              )
            else
              const SizedBox.shrink(),
            Row(
              children: [
                const Icon(
                  Icons.calendar_today_outlined,
                  size: 14,
                  color: AppColors.grey600,
                ),
                const SizedBox(width: 4),
                Text(
                  "Ajouté le ${_formatDate()}",
                  style: AppTextStyles.reserveCardStyle.copyWith(
                    fontSize: 11,
                    color: AppColors.grey600,
                  ),
                ),
              ],
            ),
          ],
        ),
      ],
    ),
  );
  
  String _formatDate() {
    // This is a placeholder - in a real app, you'd use the actual date from the model
    // For now, we'll just use the current date as an example
    final now = DateTime.now();
    return DateFormat('dd/MM/yyyy', 'fr_FR').format(now);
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
  
  Widget _buildPriorityBadge() {
    final priority = widget.reserveModel.priority?.toLowerCase() ?? '';
    IconData priorityIcon;
    String tooltip;
    
    switch (priority) {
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
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            _getPriorityColor(widget.reserveModel.priority),
            _getPriorityColor(widget.reserveModel.priority).withOpacity(0.8),
          ],
        ),
        borderRadius: BorderRadius.circular(AppBorderRadius.small),
        boxShadow: [
          BoxShadow(
            color: _getPriorityColor(widget.reserveModel.priority).withOpacity(0.3),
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
            size: 14,
          ),
          const SizedBox(width: 4),
          Text(
            widget.reserveModel.priority ?? 'Normal',
            style: AppTextStyles.reserveCardStyle.copyWith(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}
