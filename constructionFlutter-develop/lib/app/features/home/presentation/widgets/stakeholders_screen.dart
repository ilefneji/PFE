import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_advanced_avatar/flutter_advanced_avatar.dart';

import '../../../../config/app_colors.dart';
import '../../../../config/app_raduis.dart';
import '../../../../config/app_text_styles.dart';
import '../../../../config/config.dart';
import '../../../../core/widgets/custom_appbar.dart';
import '../manager/controllers/home_controller.dart';
import '../../../login/data/models/user.dart';

class StakeholdersScreen extends StatelessWidget {
  const StakeholdersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final scaffoldKey = GlobalKey<ScaffoldState>();

    return SafeArea(
      child: Scaffold(
        key: scaffoldKey,
        appBar: CustomAppBar(
          scaffoldKey: scaffoldKey,
          title: 'Parties prenantes',
        ),
        backgroundColor: Colors.white,
        body: Padding(
          padding: const EdgeInsets.all(16.0),
          child: GetBuilder<HomeController>(
            builder: (controller) {
              final users = controller.projectModel.userProjects;
              
              if (users == null || users.isEmpty) {
                return Center(
                  child: Text(
                    'Aucune partie prenante trouvée',
                    style: AppTextStyles.settingsStyle.copyWith(
                      fontSize: 16,
                      color: Colors.black54,
                    ),
                  ),
                );
              }

              return ListView.separated(
                itemCount: users.length,
                separatorBuilder: (context, index) => const SizedBox(height: 4),
                itemBuilder: (context, index) {
                  final user = users[index].user;
                  if (user == null) return const SizedBox.shrink();
                  
                  return Container(
                    height: 60,
                    width: MediaQuery.of(context).size.width,
                    decoration: BoxDecoration(
                      color: AppColors.greyCard,
                      borderRadius: BorderRadius.circular(AppBorderRadius.small),
                    ),
                    child: ListTile(
                      minVerticalPadding: 0,
                      minLeadingWidth: 10,
                      horizontalTitleGap: 10,
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16),
                      leading: SizedBox(
                        width: 30,
                        height: 30,
                        child: user.image?.path != null
                            ? CachedNetworkImage(
                                imageBuilder: (context, imageProvider) => CircleAvatar(
                                  radius: 50,
                                  backgroundImage: imageProvider,
                                ),
                                fit: BoxFit.cover,
                                imageUrl: '${BaseUrlConfig.getBaseUrl}/${user.image?.path}',
                                placeholder: (context, url) => const CircularProgressIndicator(strokeWidth: 1),
                                errorWidget: (context, url, error) => const Icon(Icons.error),
                              )
                            : AdvancedAvatar(
                                style: const TextStyle(fontSize: 13),
                                statusSize: 13,
                                size: 30,
                                name: '${user.firstname} ${user.lastname}',
                                decoration: const BoxDecoration(
                                  color: AppColors.primaryColor,
                                  shape: BoxShape.circle,
                                ),
                              ),
                      ),
                      title: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            '${user.firstname} ${user.lastname}',
                            style: AppTextStyles.userListWithCheckBoxStyle.copyWith(
                              fontSize: 14,
                            ),
                          ),
                          Text(
                            user.email ?? '',
                            style: AppTextStyles.userListWithCheckBoxStyle.copyWith(
                              fontSize: 12,
                              fontWeight: FontWeight.w400,
                            ),
                          ),
                        ],
                      ),
                      trailing: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppColors.primaryColor.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          users[index].role ?? 'Membre',
                          style: const TextStyle(
                            color: AppColors.primaryColor,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ),
      ),
    );
  }
}
