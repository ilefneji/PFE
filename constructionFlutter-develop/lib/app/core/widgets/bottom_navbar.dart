// import 'package:constructionflutter/app/config/app_colors.dart';
// import 'package:constructionflutter/app/config/app_images.dart';
// import 'package:constructionflutter/app/config/app_text_styles.dart';
// import 'package:flutter/material.dart';
// import 'package:get/get.dart';
// import 'package:flutter_screenutil/flutter_screenutil.dart';
// import 'package:flutter_svg/flutter_svg.dart';
//
// import '../routes/app_routes.dart';
//
//
//
// class CustomBottomNavigationBarController extends GetxController {
//   final RxInt selectedIndex = 0.obs;
// }
//
// class CustomBottomNavigationBar extends StatelessWidget {
//   const CustomBottomNavigationBar({super.key,});
//
//   @override
//   Widget build(BuildContext context) {
//     final controller = Get.find<CustomBottomNavigationBarController>();
//     return Obx(
//           () => Container(
//             padding: EdgeInsets.zero,
//         height: 52.h,
//         width:  MediaQuery.of(context).size.width,
//         decoration: BoxDecoration(
//           color: Colors.white,
//           border: Border.all(color: AppColors.greyColor400, width: 0.3.w),
//         ),
//         child: BottomAppBar(
//           elevation: 0,
//           color: Colors.white,
//           child: Row(
//             mainAxisAlignment: MainAxisAlignment.spaceEvenly,
//             children: <Widget>[
//               BottomNavItem(
//                 icon: AppImages.homeIcon,
//                 text: 'Acceuil',
//                 routeName: AppRoutes.HOME,
//                 isSelected: controller.selectedIndex.value == 0,
//                 onTap: () {
//                   controller.selectedIndex.value = 0;
//                 },
//               ),
//               _buildDivider(),
//               BottomNavItem(
//                 icon: AppImages.calendarIcon,
//                 text: 'Calendrier',
//                 routeName: AppRoutes.CALENDAR,
//                 isSelected: controller.selectedIndex.value == 1,
//                 onTap: () {
//                   controller.selectedIndex.value = 1;
//                 },
//               ),
//               _buildDivider(),
//               BottomNavItem(
//                 icon: AppImages.moreIcon,
//                 text: 'Détails',
//                 routeName: AppRoutes.DETAILS,
//                 isSelected: controller.selectedIndex.value == 2,
//                 onTap: () {
//                   controller.selectedIndex.value = 2;
//                 },
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
//
//   Widget _buildDivider() {
//     return Container(
//       color: AppColors.borderGrey,
//       width: 0.3.h,
//       height: 25.w,
//     );
//   }
// }
//
// class BottomNavItem extends StatelessWidget {
//   final String icon;
//   final String text;
//   final String routeName;
//   final bool isSelected;
//   final VoidCallback onTap;
//
//   const BottomNavItem({
//     required this.icon,
//     required this.text,
//     required this.routeName,
//     required this.isSelected,
//     required this.onTap,
//     super.key,
//   });
//
//   @override
//   Widget build(BuildContext context) {
//     return Expanded(
//       child: InkWell(
//         onTap: () {
//           onTap();
//           Get.toNamed(routeName);
//         },
//         child: Column(
//           mainAxisAlignment: MainAxisAlignment.center,
//           mainAxisSize: MainAxisSize.min,
//           children: [
//             SvgPicture.asset(
//               icon,
//               width: 18.w,
//               height: 18.h,
//               color: isSelected ? AppColors.primaryColor : AppColors.greyColor400,
//             ),
//             SizedBox(
//               height: 0.5.h,
//             ),
//             Text(
//               text,
//               style: isSelected
//                   ? AppTextStyles.bottomStyle.copyWith(color: AppColors.primaryColor)
//                   : AppTextStyles.bottomStyle,
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }