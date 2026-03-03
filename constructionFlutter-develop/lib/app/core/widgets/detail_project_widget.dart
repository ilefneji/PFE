import 'package:constructionflutter/app/config/app_text_styles.dart';
import 'package:constructionflutter/app/core/helpers/helpers.dart';
import 'package:constructionflutter/app/features/home/data/models/project.dart';
import 'package:constructionflutter/app/features/lots/data/models/lot_model.dart';
import 'package:constructionflutter/app/features/lots/presentation/manager/controllers/lot_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../config/app_colors.dart';
import '../../config/app_raduis.dart';
import '../../features/home/presentation/manager/controllers/home_controller.dart'; // Corrected import

class DetailsProjectWidget extends StatelessWidget {
  final ProjectModel? projectModel;
  final LotModel? lotModel;

  const DetailsProjectWidget({
    this.projectModel,
    this.lotModel,
    super.key,
  }); // Fixed constructor

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<HomeController>();

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Theme(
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
                color: const Color.fromARGB(255, 82, 91, 86),
                fontSize: 14,
                fontWeight: FontWeight.w500,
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
                  borderRadius: BorderRadius.all(
                    Radius.circular(AppBorderRadius.medium),
                  ),
                  color: AppColors.greyCard,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment:
                      CrossAxisAlignment.start, // Added crossAxisAlignment
                  children: [
                    const SizedBox(
                      height: 10,
                    ),
                    Row(
                      children: [
                        Expanded(
                          child: _buildData(
                            'Nom :',
                            lotModel?.name ?? projectModel?.name ?? '',
                            MediaQuery.of(context).size.width,
                          ),
                        ),
                        Padding(
                          padding:
                              const EdgeInsets.only(right: 12.0, bottom: 8.0),
                          child: InkWell(
                            onTap: () {
                              if (lotModel != null) {
                                final lotCtrl = Get.find<LotController>();
                                lotCtrl.lotModel = lotModel!;
                                lotCtrl.updateRedirection();
                              } else if (projectModel != null) {
                                controller.projectModel = projectModel!;
                                controller.updateRedirection();
                              }
                            },
                            child: const Icon(
                              Icons.edit,
                              color: AppColors.greyColor400,
                              size: 15,
                            ),
                          ),
                        ),
                      ],
                    ),
                    _buildData(
                        'Description :',
                        lotModel?.description ??
                            projectModel?.description ??
                            '',
                        MediaQuery.of(context).size.width),
                    _buildData(
                        'Coût estimatif :',
                        '${Helper.formatWithPeriods((lotModel?.budget ?? projectModel?.budget).toString())} TND',
                        MediaQuery.of(context).size.width),
                    _buildData(
                        'Localisation :',
                        lotModel?.localisation ??
                            projectModel?.localisation ??
                            '',
                        MediaQuery.of(context).size.width,
                        hasUnderLine: true),
                    _buildData(
                        'delais prévisionnel :',
                        '${lotModel?.delai ?? projectModel?.delai}  ${lotModel?.delaiUnity ?? projectModel?.delaiUnity}s',
                        MediaQuery.of(context).size.width),
                    _cardStartDate(
                        lotModel?.startDate ?? projectModel?.startDate),
                  ],
                ),
              )
            ],
          ),
        ),
      ),
    );
  }

Widget _buildData(
  String title,
  String description,
  double width, { // tu peux supprimer width si tu veux, il n’est plus utilisé
  bool hasUnderLine = false,
}) =>
    Padding(
      padding: const EdgeInsets.only(bottom: 10.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 15.0, right: 15.0),
            child: Text(
              title,
              style: AppTextStyles.detailProjectStyle
                  .copyWith(fontSize: 12, color: AppColors.grey700),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(left: 15.0, right: 15.0),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    description,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.detailProjectStyle.copyWith(
                      fontSize: 12,
                      color: AppColors.greyColor400,
                      fontWeight: FontWeight.w400,
                      decoration: hasUnderLine ? TextDecoration.underline : null,
                    ),
                  ),
                ),
                if (hasUnderLine) ...[
                  const SizedBox(width: 10),
                  InkWell(
                    onTap: () => Helper.openGoogleMap(
                      lotModel?.latitude ?? projectModel?.latitude,
                      lotModel?.longitude ?? projectModel?.longitude,
                    ),
                    child: const Icon(
                      Icons.open_in_new,
                      color: AppColors.primaryColor,
                      size: 18,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  Widget _cardStartDate(String? title) => Padding(
        padding: const EdgeInsets.only(bottom: 10.0, left: 12.0),
        child: Container(
          height: 20,
          width: 130,
          decoration: BoxDecoration(
              color: AppColors.grey500,
              borderRadius: BorderRadius.circular(AppBorderRadius.small)),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 5),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(left: 7.0, right: 1.0),
                  child: Text(
                    'Date début :',
                    style: AppTextStyles.detailProjectStyle
                        .copyWith(fontSize: 10, color: AppColors.grey700),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(right: 7.0),
                  child: Text(
                    title != null
                        ? Helper.formatDate(DateTime.parse(title))
                        : '',
                    style: AppTextStyles.detailProjectStyle.copyWith(
                      fontSize: 10,
                      color: AppColors.greyColor400,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
}
