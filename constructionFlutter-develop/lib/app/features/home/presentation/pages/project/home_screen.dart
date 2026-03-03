import 'package:constructionflutter/app/features/home/home.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../../config/app_colors.dart';
import '../../../../../config/app_text_styles.dart';
import '../../../../../core/core.dart';

class HomeScreen extends StatelessWidget {
  final ProjectModel projectModel;

  const HomeScreen({required this.projectModel, super.key});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.all(8.0),
        child: SizedBox(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              UserListWidget(
                userList: projectModel.userProjects?.map((e) => e.user).where((user) => user != null).toList() ?? [],
                onTap: () {
                  Get.toNamed(AppRoutes.LIST_USER, arguments: {
                    'idProject': projectModel.id,
                    'listUsers': projectModel.userProjects?.map((e) => e.user).where((user) => user != null).toList() ?? [],
                  });
                },
              ),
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
                      'Aperçu',
                      style: AppTextStyles.cardStyle.copyWith(
                        color: const Color.fromARGB(255, 83, 91, 82),
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    collapsedBackgroundColor: AppColors.greyCard,
                    backgroundColor: const Color.fromARGB(255, 150, 34, 34),
                    childrenPadding: EdgeInsets.zero,
                    tilePadding: const EdgeInsets.symmetric(horizontal: 10),
                    iconColor: AppColors.greyColor400,
                    collapsedIconColor: AppColors.greyColor400,
                    children: <Widget>[
                      DetailsProjectWidget(
                        projectModel: projectModel,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      );
}
