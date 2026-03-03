import 'package:flutter/material.dart';
import 'package:get/get.dart'; // Import the Get package

import '../../../../core/core.dart';
import '../../calendar.dart';

class CalendarScreen extends StatelessWidget {
  const CalendarScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<CalendarController>();
    final GlobalKey<ScaffoldState> scaffoldKey = GlobalKey<ScaffoldState>();

    return Scaffold(
      key: scaffoldKey,
      resizeToAvoidBottomInset: true,
      // Set this to true
      appBar: CustomAppBar(
        scaffoldKey: scaffoldKey,
        isMainMenu: true,
        title: 'Calendrier',
      ),
      backgroundColor: Colors.white,
      body: Column(
        children: [
          MenuScrollWidget(
            onItemSelected: (selectedItem) {
              controller.indexScreen.value = selectedItem;
            },
            menuItems: const ['Calendrier', 'Mission du jour'],
          ),
          Expanded(
              child: SingleChildScrollView(
                  child: _buildSelectedScreen(controller))),
        ],
      ),
      floatingActionButton: const CustomFloatButton(
        path: 'dddd',
        slug: 'calendar',
        name: 'Calendrier',
      ),
    );
  }

  Widget _buildSelectedScreen(controller) => Obx(() {
        switch (controller.indexScreen.value) {
          case 0:
            return const CalendarWidget();
          case 1:
            return const MissionOfTheDay();

          default:
            return const SizedBox.shrink(); // Handle default case
        }
      });
}
