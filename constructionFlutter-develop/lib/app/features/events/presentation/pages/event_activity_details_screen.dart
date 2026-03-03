import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/widgets/custom_appbar.dart';
import '../../../../core/widgets/custom_drawer.dart';
import '../../data/models/event_model.dart';
import '../widgets/activity_card_widget.dart';

class EventActivityDetailScreen extends StatelessWidget {
  const EventActivityDetailScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Retrieve the passed EventModel
    final ActivityElement eventActivity = Get.arguments;

    final GlobalKey<ScaffoldState> scaffoldKey = GlobalKey<ScaffoldState>();

    return Scaffold(
      key: scaffoldKey,
      appBar: CustomAppBar(
        isMainMenu: true,
        scaffoldKey: scaffoldKey,
        title: eventActivity.activity?.name ?? '', // Safely access the event name
      ),
      endDrawer: CustomDrawer(
        isMainDrawer: false,
        title: eventActivity.activity?.name ?? '',
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) => SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: constraints.maxHeight,
                minWidth: constraints.maxWidth,
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 8.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: eventActivity.tasks.map((control) =>
                    ActivityCard(task: control)
                  ).toList(),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
