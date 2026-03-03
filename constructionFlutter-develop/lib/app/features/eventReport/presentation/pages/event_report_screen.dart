import 'package:constructionflutter/app/features/events/data/models/control_rapport_model.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/widgets/custom_appbar.dart';
import '../../../../core/widgets/custom_loading_widget.dart';
import '../../../../core/widgets/empty_data_widget.dart';
import '../../../events/presentation/widgets/event_rapport_widget.dart';
import '../../../events/data/models/pv_model.dart';
import '../../../events/presentation/widgets/process_verbal_widget.dart';
import '../manager/controllers/event_report_controller.dart';

class EventRapportScreen extends StatelessWidget {
  const EventRapportScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<EventRapportController>();
    final GlobalKey<ScaffoldState> scaffoldKey = GlobalKey<ScaffoldState>();

    return  Scaffold(
      key: scaffoldKey,
      appBar: CustomAppBar(
        scaffoldKey: scaffoldKey,
        title: 'Rapports et PV',
      ),
      backgroundColor: Colors.white,
      body: DefaultTabController(
        length: 2,
        child: Column(
          children: [
            const SizedBox(height: 8),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 12.0),
              child: TabBar(
                labelColor: Colors.black,
                indicatorColor: Colors.black,
                tabs: [
                  Tab(text: 'Rapport de contrôle'),
                  Tab(text: 'Procès-verbal'),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: TabBarView(
                children: [
                  // Rapport de contrôle tab
                  controller.obx(
                    (data) => _buildDataWidget(data!, controller),
                    onLoading: const Center(child: LoadingWidget()),
                    onEmpty: const Center(
                      child: EmptyDataMessage(
                        title: 'Aucun rapport trouvé',
                      ),
                    ),
                    onError: (error) => Center(child: Text(error!)),
                  ),
                  // Procès-verbal tab
                  Obx(() {
                    if (controller.isLoading.value && controller.pvList.isEmpty) {
                      return const Center(child: LoadingWidget());
                    }
                    if (controller.pvList.isEmpty) {
                      return const Center(
                        child: EmptyDataMessage(
                          title: 'Aucun procès-verbal',
                        ),
                      );
                    }
                    return _buildPvWidget(controller.pvList, controller);
                  }),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDataWidget(List<EventRapportModel> data, EventRapportController controller) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10.0),
        child: ListView.separated(
          itemCount: data.length,
          itemBuilder: (context, index) {
            final pv = data[index];
            return EventRapportCard(pv: pv);
          },
          separatorBuilder: (BuildContext context, int index) => const SizedBox(
            height: 8,
          ),
        ),
      );

  Widget _buildPvWidget(List<PvModel> data, EventRapportController controller) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10.0),
        child: ListView.separated(
          itemCount: data.length,
          itemBuilder: (context, index) {
            final pv = data[index];
            return ProcessVerbalCard(pv: pv);
          },
          separatorBuilder: (BuildContext context, int index) => const SizedBox(
            height: 8,
          ),
        ),
      );
}


