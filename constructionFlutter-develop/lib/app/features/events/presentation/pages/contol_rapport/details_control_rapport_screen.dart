import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../../config/app_colors.dart';
import '../../../../../config/app_raduis.dart';
import '../../../../../config/app_text_styles.dart';
import '../../../../../core/core.dart';
import '../../../../../core/widgets/custom_avatar_widget.dart';
import '../../../../../core/widgets/custom_avatars_list.dart';
import '../../../../../core/widgets/pdf_view_widget.dart';
import '../../../data/models/control_rapport_model.dart';
import '../../manager/controllers/pv_controller.dart';
import '../../manager/controllers/rapport_event_controller.dart';

class DetailEventRapportScreen extends StatelessWidget {
  final GlobalKey<ScaffoldState> scaffoldKey = GlobalKey<ScaffoldState>();

  DetailEventRapportScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final RapportEventController controller = Get.find();
    final Map<String, dynamic> args = Get.arguments ?? {};
    final EventRapportModel pvModel = args['pvModel'];
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: CustomAppBar(
        backButtonCallback: () {},
        scaffoldKey: scaffoldKey,
        title: 'Rapport de contrôle',
      ),
      body: Column(
        children: [
          // Scrollable content
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildPreviewWidget(pvModel),
                  const SizedBox(height: 12),
                  _buildAttendancesWidget(context, pvModel),
                  const SizedBox(height: 12),
                  _buildAbsentAttendancesWidget(context, pvModel),
                  const SizedBox(height: 12),
                  _buildObjectionWidget(context, pvModel!),
                ],
              ),
            ),
          ),
          // Fixed button at the bottom
          Column(
            children: [
              const Divider(), // Divider after content

              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Expanded(
                      child: CustomButton(
                        onPressed: () {
                          Get.to(PDFViewer(
                            id: pvModel.id,
                          ));
                        },
                        title: 'Visualiser',
                        color: Colors.white,
                        hasBorder: true,
                      ),
                    ),
                    const SizedBox(width: 10),
                    // Only show the button when the current user has NOT already approved the PV
                    if (pvModel.pvUsers != null &&
                        !pvModel.pvUsers!.any((element) {
                          final currentUserId =
                              injector<HiveHelper>().getUser()?.id;
                          // If we find the current user AND they have already approved, we should NOT show the button
                          return element.userId == currentUserId &&
                              element.approved == true;
                        })) ...[
                      Expanded(
                        child: CustomButton(
                          onPressed: () {
                            controller.approvedPv(
                                context: context, pvId: pvModel.id!);
                          },
                          title: 'Approuver',
                          color: AppColors.primaryColor,
                        ),
                      ),
                    ]
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16), // Optional padding below buttons
        ],
      ),
    );
  }
}

Widget _buildPreviewWidget(EventRapportModel pvModel) => DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.greyCard,
        borderRadius: BorderRadius.circular(AppBorderRadius.medium),
      ),
      child: Padding(
        padding: const EdgeInsets.all(10.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Aperçu',
                  style: AppTextStyles.detailProjectStyle.copyWith(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: AppColors.primaryColor,
                  ),
                ),
                const Icon(
                  Icons.edit,
                  size: 18,
                  color: Color(0xffD4D4D8),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _buildDataRow('Nom :', pvModel.nom ?? ''),
            _buildDataRow('Localisation :', pvModel.zone ?? ''),
          ],
        ),
      ),
    );

Widget _buildDataRow(String title, String description) => Padding(
      padding: const EdgeInsets.only(bottom: 10.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: AppTextStyles.detailProjectStyle.copyWith(
              fontSize: 12,
              color: AppColors.grey700,
            ),
          ),
          Text(
            description,
            maxLines: 1,
            style: AppTextStyles.detailProjectStyle.copyWith(
              fontSize: 12,
              color: AppColors.greyColor400,
              fontWeight: FontWeight.w400,
            ),
          ),
        ],
      ),
    );

Widget _buildAttendancesWidget(
        BuildContext context, EventRapportModel pvModel) =>
    Theme(
      data: Theme.of(context).copyWith(
        dividerColor: Colors.transparent,
        listTileTheme: ListTileTheme.of(context).copyWith(
          dense: true,
          minVerticalPadding: 0,
          iconColor: AppColors.greyColor400,
        ),
      ),
      child: Card(
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
        clipBehavior: Clip.antiAlias,
        margin: EdgeInsets.zero,
        child: ExpansionTile(
          title: Text(
            'Liste des participants présents',
            style: AppTextStyles.cardStyle.copyWith(
              color: AppColors.primaryColor,
              fontSize: 14,
              fontWeight: FontWeight.w700,
            ),
          ),
          collapsedBackgroundColor: AppColors.greyCard,
          backgroundColor: AppColors.greyCard,
          childrenPadding: EdgeInsets.zero,
          tilePadding: const EdgeInsets.symmetric(horizontal: 10),
          iconColor: AppColors.greyColor400,
          collapsedIconColor: AppColors.greyColor400,
          children: <Widget>[
            Container(
              width: MediaQuery.of(context).size.width,
              decoration: const BoxDecoration(
                borderRadius:
                    BorderRadius.all(Radius.circular(AppBorderRadius.medium)),
                color: AppColors.greyCard,
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildAttendanceRow(
                      'Liste des participants qui ont approuvé',
                      const Color(0xff22C55E),
                      pvModel.pvUsers
                              ?.where((element) => element.approved == true)
                              .map((element) => element.user)
                              .toList() ??
                          [],
                    ),
                    const SizedBox(height: 10),
                    _buildAttendanceRow(
                      'Liste des participants qui n’ont pas approuvé',
                      const Color(0xffEF4444),
                      pvModel.pvUsers
                              ?.where((element) => element.approved == false)
                              .map((element) => element.user)
                              .toList() ??
                          [],
                    ),
                    const SizedBox(height: 10),
                    _buildAttendanceRow(
                      'Liste des participants qui n’ont pas encore voté',
                      const Color(0xff52525B),
                      pvModel.pvUsers
                              ?.where((element) => element.approved == null)
                              .map((element) => element.user)
                              .toList() ??
                          [],
                    ),
                    const SizedBox(height: 15),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );

Widget _buildAbsentAttendancesWidget(
        BuildContext context, EventRapportModel pvModel) =>
    Theme(
      data: Theme.of(context).copyWith(
        dividerColor: Colors.transparent,
        listTileTheme: ListTileTheme.of(context).copyWith(
          dense: true,
          minVerticalPadding: 0,
          iconColor: AppColors.greyColor400,
        ),
      ),
      child: Card(
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
        clipBehavior: Clip.antiAlias,
        margin: EdgeInsets.zero,
        child: ExpansionTile(
          title: Text(
            'Liste des participants absents',
            style: AppTextStyles.cardStyle.copyWith(
              color: AppColors.primaryColor,
              fontSize: 14,
              fontWeight: FontWeight.w700,
            ),
          ),
          collapsedBackgroundColor: AppColors.greyCard,
          backgroundColor: AppColors.greyCard,
          childrenPadding: EdgeInsets.zero,
          tilePadding: const EdgeInsets.symmetric(horizontal: 10),
          iconColor: AppColors.greyColor400,
          collapsedIconColor: AppColors.greyColor400,
          children: <Widget>[
            Container(
              width: MediaQuery.of(context).size.width,
              decoration: const BoxDecoration(
                borderRadius:
                    BorderRadius.all(Radius.circular(AppBorderRadius.medium)),
                color: AppColors.greyCard,
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildAttendanceRow(
                      null,
                      const Color(0xff22C55E),
                      pvModel.pvUsers
                              ?.where((element) => element.statut == 'absent')
                              .map((element) => element.user)
                              .toList() ??
                          [],
                    ),
                    const SizedBox(height: 15),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );

Widget _buildObjectionWidget(BuildContext context, EventRapportModel pvModel) =>
    GetBuilder<RapportEventController>(
      builder: (controller) {
        // Always use the latest PV model from arguments to ensure we have the most recent data
        final EventRapportModel currentPvModel =
            Get.arguments['pvModel'] ?? pvModel;

        return Theme(
          data: Theme.of(context).copyWith(
            dividerColor: Colors.transparent,
            listTileTheme: ListTileTheme.of(context).copyWith(
              dense: true,
              minVerticalPadding: 0,
              iconColor: AppColors.greyColor400,
            ),
          ),
          child: Card(
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
            clipBehavior: Clip.antiAlias,
            margin: EdgeInsets.zero,
            child: ExpansionTile(
              title: Row(
                children: [
                  Text(
                    'Objections',
                    style: AppTextStyles.cardStyle.copyWith(
                      color: const Color(0xffEF4444),
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(width: 8),
                  // Show count of objections
                  if (currentPvModel.listObjections != null &&
                      currentPvModel.listObjections!.isNotEmpty)
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: const Color(0xffEF4444).withOpacity(0.1),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        '${currentPvModel.listObjections!.length}',
                        style: TextStyle(
                            color: const Color(0xffEF4444), fontSize: 12),
                      ),
                    ),
                ],
              ),
              initiallyExpanded: true,
              // Always show objections by default
              collapsedBackgroundColor: AppColors.greyCard,
              backgroundColor: AppColors.greyCard,
              childrenPadding: EdgeInsets.zero,
              tilePadding: const EdgeInsets.symmetric(horizontal: 10),
              iconColor: AppColors.greyColor400,
              collapsedIconColor: AppColors.greyColor400,
              children: <Widget>[
                Container(
                  width: MediaQuery.of(context).size.width,
                  decoration: const BoxDecoration(
                    borderRadius: BorderRadius.all(
                        Radius.circular(AppBorderRadius.medium)),
                    color: AppColors.greyCard,
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildObjectionRow(
                            context,
                            currentPvModel.id!,
                            '',
                            true,
                            injector<HiveHelper>().getUser()?.image?.path,
                            injector<HiveHelper>().getUser()?.firstname,
                            injector<HiveHelper>().getUser()?.lastname,
                            userId: injector<HiveHelper>().getUser()?.id,
                            currentUserId:
                                injector<HiveHelper>().getUser()?.id),
                        const SizedBox(height: 15),
                        // Display objections with animation for better UX
                        ...?currentPvModel.listObjections
                            ?.map((e) => AnimatedContainer(
                                  duration: const Duration(milliseconds: 300),
                                  margin: const EdgeInsets.only(bottom: 12.0),
                                  child: _buildObjectionRow(
                                    context,
                                    currentPvModel.id!,
                                    e.objection ?? '',
                                    false,
                                    e.user?.image,
                                    e.user?.firstname,
                                    e.user?.lastname,
                                    userId: e.userId,
                                    currentUserId:
                                        injector<HiveHelper>().getUser()?.id,
                                  ),
                                )),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );

Widget _buildObjectionRow(BuildContext context, int pvId, String objection,
    bool isInput, String? path, String? firstname, String? lastname,
    {int? userId, int? currentUserId}) {
  // Check if the message is from the current user
  final bool isCurrentUser =
      userId != null && currentUserId != null && userId == currentUserId;

  if (isInput) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        CustomAvatar(
          firstname: firstname,
          lastname: lastname,
          path: path,
          radius: 15,
          borderWidth: 0.5,
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Obx(() {
            final controller = Get.find<RapportEventController>();
            return Row(
              children: [
                Expanded(
                  child: CustomInputField(
                    hintText: 'Rédiger une objection',
                    controller: controller.objectionController,
                  ),
                ),
                controller.isLoading.value
                    ? const Padding(
                        padding: EdgeInsets.all(8.0),
                        child: SizedBox(
                          width: 24,
                          height: 24,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(
                                AppColors.primaryColor),
                          ),
                        ),
                      )
                    : FloatingActionButton(
                        mini: true,
                        backgroundColor: AppColors.primaryColor,
                        elevation: 0,
                        tooltip: 'Envoyer l\'objection',
                        child: const Icon(Icons.send, color: Colors.white),
                        onPressed: () {
                          controller.addObjection(context: context, pvId: pvId);
                        },
                      ),
              ],
            );
          }),
        )
      ],
    );
  } else {
    return Row(
      mainAxisAlignment:
          isCurrentUser ? MainAxisAlignment.end : MainAxisAlignment.start,
      children: [
        if (!isCurrentUser) ...[
          CustomAvatar(
            firstname: firstname,
            lastname: lastname,
            path: path,
            radius: 15,
            borderWidth: 0.5,
          ),
          const SizedBox(width: 10),
        ],
        Container(
          constraints: BoxConstraints(
            maxWidth: MediaQuery.of(context).size.width * 0.7,
          ),
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
          decoration: BoxDecoration(
            color: isCurrentUser
                ? AppColors.primaryColor.withOpacity(0.1)
                : Colors.white,
            borderRadius: BorderRadius.circular(AppBorderRadius.medium),
            border: Border.all(
              color: isCurrentUser
                  ? AppColors.primaryColor.withOpacity(0.3)
                  : Colors.grey.withOpacity(0.2),
              width: 1,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 5,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Text(
            objection,
            softWrap: true,
            overflow: TextOverflow.visible,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w400,
              height: 1.4,
              color: isCurrentUser ? Colors.black87 : Colors.black,
            ),
          ),
        ),
        if (isCurrentUser) ...[
          const SizedBox(width: 10),
          CustomAvatar(
            firstname: firstname,
            lastname: lastname,
            path: path,
            radius: 15,
            borderWidth: 0.5,
          ),
        ],
      ],
    );
  }
}

Widget _buildAttendanceRow(String? title, Color color, List<User?> users) {
  final avatars = users
          .map((user) => CustomAvatar(
                firstname: user?.firstname,
                lastname: user?.lastname,
                path: user?.image,
                radius: 10,
              ))
          .toList() ??
      [];

  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      if (title != null)
        Text(
          title!,
          style: AppTextStyles.cardStyle.copyWith(
            color: color,
            fontSize: 12,
            fontWeight: FontWeight.w500,
          ),
        ),
      AvatarRow(
        avatarSize: 40,
        infoWidgetSize: 40,
        avatars: avatars,
      ),
    ],
  );
}

String _getAvatarUrl(int n) => 'https://i.pravatar.cc/150?img=$n';
