import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/core.dart';
import '../../../events/presentation/manager/controllers/event_controller.dart';
import '../manager/controllers/home_controller.dart';
import '../widgets/event_home_widget.dart';
import '../widgets/home_widget.dart';

class HomeMainScreen extends StatelessWidget {
  final GlobalKey<ScaffoldState> scaffoldKey = GlobalKey<ScaffoldState>();
  final HomeController controller = Get.find();

  HomeMainScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
        key: scaffoldKey,
        resizeToAvoidBottomInset: true,
        appBar: CustomAppBar(
          title: 'Acceuil',
          isMainMenu: true,
          scaffoldKey: scaffoldKey,
        ),
        endDrawer: CustomDrawer(),
        backgroundColor: Colors.white,
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            MenuScrollWidget(
              onItemSelected: (selectedItem) => 
                controller.selectedItemHome.value = selectedItem,
              menuItems: const ['Projets', 'Évènements'],
            ),
            Expanded(child: _buildSelectedScreen()),
          ],
        ),
        floatingActionButton: Obx(
          () => controller.selectedItemHome.value == 0
              ? const CustomFloatButton(path: AppRoutes.ADD_PROJECT, slug: 'project', name: 'projet')
              : const SizedBox.shrink(),
        ),
      );

  Widget _buildSelectedScreen() => Obx(() {
        switch (controller.selectedItemHome.value) {
          case 0:
            return const HomeWidget();
          case 1:
            Get.lazyPut<EventController>(() => EventController());
            final eventController = Get.find<EventController>();
            eventController.idProject = null;
            eventController.getAllEventsByIdUser();
            return const EventHomeWidget();
          default:
            return const SizedBox.shrink();
        }
      });
}
