import 'package:constructionflutter/app/features/zone/presentation/pages/zone_content_screen.dart';
import 'package:flutter/material.dart';

import '../../../../core/core.dart';

class ZoneScreen extends StatelessWidget {
  const ZoneScreen({super.key});

  @override
  Widget build(BuildContext context) {


    final GlobalKey<ScaffoldState> scaffoldKey = GlobalKey<ScaffoldState>();
    return Scaffold(
      key: scaffoldKey,
      appBar: CustomAppBar(
        isMainMenu: true,
        scaffoldKey: scaffoldKey,
        title: 'Plans de références' ?? '', // Use null-aware operator here
      ),
      backgroundColor: Colors.white,
      endDrawer: CustomDrawer(
        isMainDrawer: false,
        title:'Plan',
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,  // Prevent the column from expanding to take all available space

        children: [
          _buildMenu(), // Ensure projectModel is not null
          _buildSelectedScreen(),
        ],
      ),
      floatingActionButton:  const CustomFloatButton(
        slug: 'zone',
        name: 'Plan',
          path: AppRoutes.ADD_ZONE,

      ),
    );
  }

  Widget _buildMenu() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [

      /* DetailsProjectWidget(
        projectModel: projectModel,
      ), */
      MenuScrollWidget(
        menuItems: const [
          'Plans',
        ],
        onItemSelected: (selectedIndex) {
        },
      ),
    ],
  );

  Widget _buildSelectedScreen() =>
      ZoneContentScreen();
    }
