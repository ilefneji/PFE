import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_advanced_avatar/flutter_advanced_avatar.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import '../../../../config/config.dart';
import '../../../../core/helpers/helpers.dart';
import '../../../../core/routes/app_routes.dart';
import '../../../../core/widgets/custom_avatars_list.dart';
import '../../data/models/event_model.dart';
import '../manager/controllers/event_controller.dart';
class EventCardWidget extends StatefulWidget {
  final EventModel eventModel;

  const EventCardWidget({required this.eventModel, super.key});

  @override
  State<EventCardWidget> createState() => _EventCardWidgetState();
}

class _EventCardWidgetState extends State<EventCardWidget> with SingleTickerProviderStateMixin {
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
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildDateEvent(),
        AnimatedBuilder(
          animation: _animationController,
          builder: (context, child) => Transform.scale(
            scale: _scaleAnimation.value,
            child: GestureDetector(
              onTapDown: (_) {
                _animationController.forward();
                HapticFeedback.lightImpact();
              },
              onTapUp: (_) async {
                _animationController.reverse();
                final EventModel? event = await Get.find<EventController>().getEventById(widget.eventModel.id ?? -1, context);
                Get.find<EventController>().idEvent = event?.id;
                Get.find<EventController>().nameEvent = event?.name;
                
                await Get.toNamed(
                  AppRoutes.EVENT,
                  arguments: {'eventModel': event},
                );
              },
              onTapCancel: () {
                _animationController.reverse();
              },
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 16),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(AppBorderRadius.medium),
                  color: Colors.white,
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
                    _buildEventHeader(),
                    _bodyWidget(),
                  ],
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 16), // Add spacing between cards
      ],
    );
  }

  Widget _buildEventHeader() => Container(
    padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
    decoration: BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          AppColors.white,
          AppColors.grey100.withOpacity(0.5),
        ],
      ),
      borderRadius: const BorderRadius.only(
        topLeft: Radius.circular(AppBorderRadius.medium),
        topRight: Radius.circular(AppBorderRadius.medium),
      ),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(
              Icons.event_note,
              color: AppColors.primaryColor,
              size: 20,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                widget.eventModel.name ?? 'Événement sans nom',
                style: AppTextStyles.cardStyle.copyWith(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            if (widget.eventModel.duration != null) _buildDurationBadge(),
          ],
        ),
        if (widget.eventModel.project?.name != null) ...[  
          const SizedBox(height: 8),
          Row(
            children: [
              const Icon(
                Icons.business,
                color: AppColors.grey600,
                size: 16,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  widget.eventModel.project?.name ?? '',
                  style: AppTextStyles.reserveCardStyle.copyWith(
                    color: AppColors.grey700,
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ],
      ],
    ),
  );
  
  Widget _buildDurationBadge() => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
    decoration: BoxDecoration(
      color: AppColors.primaryColor.withOpacity(0.1),
      borderRadius: BorderRadius.circular(12),
    ),
    child: Text(
      widget.eventModel.duration ?? '',
      style: AppTextStyles.reserveCardStyle.copyWith(
        color: AppColors.primaryColor,
        fontWeight: FontWeight.w500,
        fontSize: 12,
      ),
    ),
  );

  Widget _buildDateEvent() {
    final DateTime eventDate = DateTime.parse(widget.eventModel.date ?? DateTime.now().toString());
    final String formattedDate = Helper.formatDateEvent(eventDate);
    final bool isToday = _isToday(eventDate);
    
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: isToday
                  ? [AppColors.primaryColor, AppColors.primaryColor.withOpacity(0.8)]
                  : [AppColors.grey700, AppColors.grey600],
              ),
              borderRadius: BorderRadius.circular(AppBorderRadius.small),
              boxShadow: [
                BoxShadow(
                  color: (isToday ? AppColors.primaryColor : AppColors.grey600).withOpacity(0.3),
                  blurRadius: 4,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  isToday ? Icons.today : Icons.calendar_today,
                  color: Colors.white,
                  size: 16,
                ),
                const SizedBox(width: 6),
                Text(
                  formattedDate,
                  style: AppTextStyles.cardStyle.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w500,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
  
  bool _isToday(DateTime date) {
    final now = DateTime.now();
    return date.year == now.year && date.month == now.month && date.day == now.day;
  }

  Widget _bodyWidget() => Container(
    padding: const EdgeInsets.all(16),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Time and location row
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Time section
            _buildTimeSection(),
            const SizedBox(width: 16),
            // Location section
            Expanded(
              child: _buildLocationSection(),
            ),
          ],
        ),
        const SizedBox(height: 16),
        // Divider
        const Divider(height: 1, color: AppColors.grey300),
        const SizedBox(height: 16),
        // Participants section
        _buildParticipantsSection(),
      ],
    ),
  );
  
  Widget _buildTimeSection() => Container(
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: AppColors.grey100,
      borderRadius: BorderRadius.circular(AppBorderRadius.small),
      border: Border.all(color: AppColors.grey300, width: 1),
    ),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Clock icon with gradient background
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                AppColors.primaryColor,
                AppColors.primaryColor.withOpacity(0.8),
              ],
            ),
            shape: BoxShape.circle,
          ),
          child: const Icon(
            Icons.access_time_rounded,
            color: Colors.white,
            size: 16,
          ),
        ),
        const SizedBox(height: 8),
        // Start-End time
        Text(
          '${widget.eventModel.startHour ?? "--:--"} - ${widget.eventModel.endHour ?? "--:--"}',
          style: AppTextStyles.cardStyle.copyWith(
            fontWeight: FontWeight.w600,
            fontSize: 14,
            color: AppColors.grey800,
          ),
        ),
      ],
    ),
  );
  
  Widget _buildLocationSection() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      if (widget.eventModel.zone != null && widget.eventModel.zone!.isNotEmpty) ...[  
        Row(
          children: [
            const Icon(
              Icons.place_outlined,
              color: AppColors.grey700,
              size: 16,
            ),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                widget.eventModel.zone!,
                style: AppTextStyles.cardStyle.copyWith(
                  fontWeight: FontWeight.w500,
                  fontSize: 14,
                  color: AppColors.grey800,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
      ],
      if (widget.eventModel.description != null && widget.eventModel.description!.isNotEmpty) ...[  
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(
              Icons.description_outlined,
              color: AppColors.grey700,
              size: 16,
            ),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                widget.eventModel.description!,
                style: AppTextStyles.cardStyle.copyWith(
                  fontWeight: FontWeight.w400,
                  fontSize: 13,
                  color: AppColors.grey700,
                  height: 1.3,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ],
    ],
  );
  
  Widget _buildParticipantsSection() => Row(
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    children: [
      // Participants label
      Row(
        children: [
          const Icon(
            Icons.people_outline,
            color: AppColors.primaryColor,
            size: 18,
          ),
          const SizedBox(width: 8),
          Text(
            'Participants',
            style: AppTextStyles.cardStyle.copyWith(
              fontWeight: FontWeight.w600,
              fontSize: 14,
              color: AppColors.grey800,
            ),
          ),
        ],
      ),
      // Avatar stack
      _buildAvatarStack(),
    ],
  );

  Widget _buildAvatarStack() {
    final avatars = widget.eventModel.eventUsers?.where((role) => role.user != null).map((role) {
      final user = role.user!;
      final String? imageUrl = user.image?.path != null ? '${BaseUrlConfig.getBaseUrl}/${user.image!.path}' : null;

      return imageUrl != null
          ? CachedNetworkImage(
              imageBuilder: (context, imageProvider) => Container(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 2),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 4,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: CircleAvatar(
                  radius: 50,
                  backgroundImage: imageProvider,
                ),
              ),
              fit: BoxFit.cover,
              imageUrl: imageUrl,
              placeholder: (context, url) => Container(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 2),
                ),
                child: const CircleAvatar(
                  backgroundColor: AppColors.grey200,
                  child: SizedBox(
                    width: 12,
                    height: 12,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(AppColors.primaryColor),
                    ),
                  ),
                ),
              ),
              errorWidget: (context, url, error) => Container(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 2),
                ),
                child: const CircleAvatar(
                  backgroundColor: AppColors.grey200,
                  child: Icon(Icons.error, color: AppColors.danger, size: 14),
                ),
              ),
            )
          : Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 2),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: AdvancedAvatar(
                style: const TextStyle(fontSize: 7.0, fontWeight: FontWeight.bold),
                statusSize: 7.0,
                size: 24,
                name: '${user.firstname} ${user.lastname}',
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      AppColors.primaryColor,
                      AppColors.primaryColor.withOpacity(0.8),
                    ],
                  ),
                  shape: BoxShape.circle,
                ),
              ),
            );
    }).toList() ?? [];

    return avatars.isEmpty
        ? Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: AppColors.grey200,
              borderRadius: BorderRadius.circular(AppBorderRadius.small),
            ),
            child: Text(
              'Aucun participant',
              style: AppTextStyles.reserveCardStyle.copyWith(
                color: AppColors.grey600,
                fontStyle: FontStyle.italic,
                fontSize: 12,
              ),
            ),
          )
        : AvatarRow(
            avatars: avatars,
            avatarSize: 28.0,
            infoWidgetSize: 28.0,
            infoWidgetColor: AppColors.primaryColor,
          );
  }

}

