import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_advanced_avatar/flutter_advanced_avatar.dart';
import 'package:get/get.dart';

import '../../config/config.dart';
import '../../features/home/home.dart';
import '../../features/login/data/models/user.dart';
import '../../features/subscription/presentation/manager/controllers/subscription_controller.dart';
import '../core.dart';

class CustomDrawer extends StatelessWidget {
  final bool isMainDrawer;
  final String? title;
  final int? idProject;

  CustomDrawer({
    super.key,
    this.isMainDrawer = true,
    this.title,
    this.idProject,
  });

  final List<Map<String, dynamic>> drawerItemsMain = [
    {'name': 'Abonnement', 'icon': Icons.credit_card},
    {'name': 'Modifier le profil', 'icon': Icons.person},
    {'name': 'Sécurité et gestion de compte', 'icon': Icons.password},
  ];

  final List<Map<String, dynamic>> drawerItemsProject = [
    {'name': 'Parties prenantes', 'icon': Icons.person},
    {'name': 'Plans de références', 'icon': Icons.lightbulb_outline_rounded},
    {'name': 'Journal de Chantier', 'icon': Icons.book_outlined},
    {'name': 'Rapport d’événement', 'icon': Icons.paste_outlined},
    {'name': 'Document Contractuels', 'icon': Icons.save},
    {'name': 'Document de référence', 'icon': Icons.save},
    {'name': 'Galeries', 'icon': Icons.photo_library_outlined},
    {'name': 'Abonnement', 'icon': Icons.credit_card},
    {'name': 'Archiver le projet', 'icon': Icons.unarchive_outlined},
  ];
 

  List<Map<String, dynamic>> get drawerItems {
    if (isMainDrawer) return drawerItemsMain;
    final items = List<Map<String, dynamic>>.from(drawerItemsProject);
    items.add({'name': 'Modifier profil', 'icon': Icons.edit, 'action': 'editProfile'});
    items.add({'name': 'Déconnexion', 'icon': Icons.logout, 'action': 'logout'});
    return items;
  }

  @override
  Widget build(BuildContext context) {
    final User? user = injector<HiveHelper>().getUser();
    return Drawer(
      shape: const RoundedRectangleBorder(),
      elevation: 0,
      backgroundColor: Colors.white,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildAppBar(context),
          isMainDrawer == false
              ? Container(
                  height: 70,
                  decoration: const BoxDecoration(color: Color(0xFFFAFAFA)),
                  child: Center(
                    child: Text(
                      title ?? '',
                      style: AppTextStyles.settingsStyle.copyWith(
                        fontSize: 18,
                        color: Colors.black,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                  ),
                )
              : Container(
                  height: 150,
                  decoration: const BoxDecoration(color: Color(0xFFFAFAFA)),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      user?.image?.path != null
                          ? CachedNetworkImage(
                              imageBuilder: (context, imageProvider) =>
                                  CircleAvatar(
                                radius: 50,
                                backgroundImage: imageProvider,
                              ),
                              fit: BoxFit.cover,
                              height: 50,
                              width: 50,
                              imageUrl:
                                  '${BaseUrlConfig.getBaseUrl}/${user?.image?.path}',
                              placeholder: (context, url) =>
                                  const CircularProgressIndicator(
                                      strokeWidth: 1),
                              errorWidget: (context, url, error) =>
                                  const Icon(Icons.error),
                            )
                          : AdvancedAvatar(
                              size: 50,
                              statusSize: 4,
                              style: AppTextStyles.settingsStyle.copyWith(
                                fontSize: 17,
                                color: Colors.white,
                              ),
                              name: '${user?.firstname} ${user?.lastname}',
                              decoration: const BoxDecoration(
                                color: AppColors.primaryColor,
                                shape: BoxShape.circle,
                              ),
                            ),
                      const SizedBox(height: 20),
                      // Add some spacing between the avatar and text
                      _buildUserInfoText(user),
                    ],
                  ),
                ),
          Expanded(
            child: _buildDrawerList(),
          ),
          _buildUserInfoSection(user),
        ],
      ),
    );
  }

  AppBar _buildAppBar(BuildContext context) => AppBar(
        backgroundColor: Colors.white,
        elevation: 0, // Remove shadow
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => Navigator.pop(context),
        ),
        automaticallyImplyLeading: false,
      );

  Widget _buildDrawerList() => ColoredBox(
        color: Colors.white,
        child: ListView.builder(
          itemCount: drawerItems.length,
          itemBuilder: (BuildContext context, int index) => _buildMenuItem(
            drawerItems[index]['icon'],
            drawerItems[index]['name'],
            () async => await _handleMenuItemTap(index, context),
          ),
        ),
      );

  Widget _buildMenuItem(
      IconData icon, String itemName, VoidCallback onPressed) {
    final colorText =
        icon == Icons.unarchive_outlined ? AppColors.danger : Colors.black;
    final colorIcon =
        icon == Icons.unarchive_outlined ? AppColors.danger : AppColors.grey700;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2, horizontal: 15),
      child: SizedBox(
        height: 40,
        width: 260,
        child: TextButton(
          onPressed: onPressed,
          child: Row(
            children: [
              Icon(
                icon,
                color: colorIcon,
                size: 20,
              ),
              const SizedBox(width: 10),
              Text(
                itemName,
                style: AppTextStyles.settingsStyle.copyWith(
                  fontSize: 12,
                  color: colorText,
                  fontWeight: FontWeight.w400,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _handleMenuItemTap(int index, BuildContext context) async {
    // Close the drawer first before any navigation
    Navigator.pop(context);
    
    if (isMainDrawer) {
      switch (index) {
        case 0: // Abonnement in main drawer
          final userId = injector<HiveHelper>().getUser()?.id;
          if (userId != null) {
            if (!Get.isRegistered<SubscriptionController>()) {
              Get.lazyPut(() => SubscriptionController());
            }
            final int organizationId = injector<HiveHelper>().getUser()?.organizationId ?? -1;
            await Get.find<SubscriptionController>().getSubscriptionsByUserId(userId, organizationId);
            await Get.toNamed(AppRoutes.SUBSCRIPTION);
          }
          break;
        case 1:
          await Get.toNamed(AppRoutes.SETTINGS);
          break;
        case 2:
          await Get.toNamed(AppRoutes.MENU_SELECT);
          break;
      }
    } else {
      final item = drawerItems[index];
      switch (item['action']) {
        case 'editProfile':
          await Get.toNamed(AppRoutes.SETTINGS);
          break;
        case 'logout':
          await injector<HiveHelper>().logout();
          await Get.offAllNamed(AppRoutes.LOGIN);
          break;
        default:
          switch (index) {
            case 0:
              await Get.toNamed(AppRoutes.STAKEHOLDERS);
              break;
            case 1:
              await Get.toNamed(AppRoutes.ZONE);
              break;
            case 2:
              await Get.toNamed(AppRoutes.JOURNALS, arguments: {'projectId': idProject});
              break;
            case 3:
              await Get.toNamed(AppRoutes.EVENT_REPORT);
              break;
            case 4:
              await Get.toNamed(AppRoutes.FOLDERS);
              break;
            case 5:
              await Get.toNamed(AppRoutes.CENTRE_PARTAGE);
              break;
            case 6:
              await Get.toNamed(AppRoutes.GALLERY);
              break;
            case 7:
              if (!Get.isRegistered<SubscriptionController>()) {
                Get.lazyPut(() => SubscriptionController());
              }
              await Get.find<SubscriptionController>().getSubscriptionsByProjectId();
              await Get.toNamed(AppRoutes.SUBSCRIPTION);
              break;
            case 8:
              Future.delayed(const Duration(milliseconds: 100), () {
                showArchiveProjectDialog(title ?? '', context, idProject ?? 0);
              });
              break;
          }
      }
    }
  }

  Widget _buildUserInfoSection(User? user) {
    if (isMainDrawer) {
      return _buildMenuItem(Icons.logout, 'Déconnexion', () async {
        await injector<HiveHelper>().logout();
        await Get.offAllNamed(AppRoutes.LOGIN);
      });
    } else {
      final imagePath = user?.image?.path;
      return ColoredBox(
        color: const Color(0xFFFAFAFA),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 20),
          child: Row(
            children: [
              imagePath != null
                  ? CachedNetworkImage(
                      imageBuilder: (context, imageProvider) => CircleAvatar(
                        radius: 50,
                        backgroundImage: imageProvider,
                      ),
                      fit: BoxFit.cover,
                      height: 25,
                      width: 25,
                      imageUrl: '${BaseUrlConfig.getBaseUrl}/$imagePath',
                      placeholder: (context, url) =>
                          const CircularProgressIndicator(strokeWidth: 1),
                      errorWidget: (context, url, error) =>
                          const Icon(Icons.error),
                    )
                  : AdvancedAvatar(
                      size: 24,
                      statusSize: 4,
                      style: AppTextStyles.settingsStyle.copyWith(
                        fontSize: 13,
                        color: Colors.white,
                      ),
                      name: '${user?.firstname} ${user?.lastname}',
                      decoration: const BoxDecoration(
                        color: AppColors.primaryColor,
                        shape: BoxShape.circle,
                      ),
                    ),
              const SizedBox(width: 10),
              // Add some spacing between the avatar and text
              _buildUserInfoText(user),
            ],
          ),
        ),
      );
    }
  }

  Column _buildUserInfoText(User? user) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${user?.firstname} ${user?.lastname}',
            style: AppTextStyles.settingsStyle.copyWith(
              fontSize: 14,
              color: Colors.black,
              fontWeight: FontWeight.w700,
            ),
          ),
          Text(
            user?.function ?? '',
            style: AppTextStyles.settingsStyle.copyWith(
              fontSize: 12,
              color: Colors.black,
              fontWeight: FontWeight.w400,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      );

  void showArchiveProjectDialog(
      String projectName, BuildContext context, int idProject) {
    Get.dialog(
      Dialog(
        elevation: 0,
        backgroundColor: Colors.black.withOpacity(0.8),
        // Black background with opacity
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4.0)),
        // No radius
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  const Icon(Icons.error_outline_rounded,
                      color: Colors.red, size: 22),
                  // Icon next to the title
                  const SizedBox(width: 10),
                  Text(
                    "Action irréversible !",
                    style: AppTextStyles.navMenuStyle.copyWith(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 15),
              Text(
                "Vous êtes sur le point d'archiver le projet \"$projectName\". "
                "Cette action est irréversible et rendra le projet accessible uniquement en lecture seule. "
                "Aucun changement ne sera possible après l'archivage.",
                style: AppTextStyles.navMenuStyle.copyWith(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.w400,
                ),
              ),
              const SizedBox(height: 15),
              Text(
                "Voulez-vous vraiment archiver ce projet ?",
                style: AppTextStyles.navMenuStyle.copyWith(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.w400,
                ),
              ),
              const SizedBox(height: 20),
              _buildDialogButtons(context, idProject),
            ],
          ),
        ),
      ),
      barrierColor: Colors.black.withOpacity(0.5),
      // Dims the background behind the dialog
      barrierDismissible: true, // Allow dismiss by tapping outside
    );
  }

  Row _buildDialogButtons(BuildContext context, int idProject) => Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          CustomButton(
            width: 80,
            title: 'Archiver',
            color: AppColors.danger,
            onPressed: () {
              Get.find<HomeController>().archiveProject(context, idProject);
            },
          ),
          const SizedBox(width: 10),
          CustomButton(
            width: 80,
            title: 'Annuler',
            onPressed: () {
              // Close the dialog
              Get.back();
            },
          ),
        ],
      );
}
