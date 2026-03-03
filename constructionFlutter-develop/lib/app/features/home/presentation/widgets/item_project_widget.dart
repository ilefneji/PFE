import 'package:flutter/material.dart';

import '../../../../config/config.dart';

class ItemProjectWidget extends StatelessWidget {
  final String title;
  final List<String> list;

  const ItemProjectWidget({
    super.key,
    required this.title,
    required this.list,
  });

  @override
  Widget build(BuildContext context) => Container(
      width: MediaQuery.of(context).size.width,
      decoration: const BoxDecoration(
        borderRadius: BorderRadius.all(
          Radius.circular(AppBorderRadius.medium),
        ),
        color: AppColors.greyCard,
      ),
      child: Padding(
        padding: const EdgeInsets.only(left: 15.0, top: 10, bottom: 10, right: 10),
        child:  Column(
          crossAxisAlignment: CrossAxisAlignment.start, // Added crossAxisAlignment
          children: [
            Row(
              children: [
                Text(
                    title,
                    style: AppTextStyles.detailProjectStyle.copyWith(fontSize: 14),
                  ),
                           const Spacer(),
                const Icon(Icons.add , size: 20, color: AppColors.borderGrey,)
              ],
            ),
            const SizedBox(height: 8,),
            Wrap(
              spacing: 8.0,
              runSpacing: 8.0,
              children: _buildItems(),
            )
          ],
        ),
      ),
    );

  List<Widget> _buildItems() => list.map((item) {
      return _buildCategoryItem(item);
    }).toList();
  Widget _buildCategoryItem(String item) => Container(
      height: 24,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.all(Radius.circular(AppBorderRadius.small)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 7),
        child: Text(
          item,
          style: AppTextStyles.cardStyle.copyWith(fontWeight: FontWeight.w400, fontSize: 10),
        ),
      ),
    );

}
