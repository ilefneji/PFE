import 'package:constructionflutter/app/core/widgets/empty_data_widget.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/widgets/custom_loading_widget.dart';
import '../../../events/data/models/event_model.dart';
import '../../../events/presentation/manager/controllers/event_controller.dart';
import '../../../events/presentation/widgets/event_card_widget.dart';

class EventHomeWidget extends StatelessWidget {
  const EventHomeWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<EventController>();

    return controller.obx(
          (data) => _buildDataWidget(data!, controller),
      onLoading: const Center(child: LoadingWidget()),
      onEmpty: const Center(child: EmptyDataMessage(title: 'Aucun événement actuellement.')),
      onError: (error) => Center(child: Text(error!)),
    );
  }

  Widget _buildDataWidget(List<EventModel> data, EventController controller) => Expanded(
    child: ListView.separated(
      itemCount: data.length,
      itemBuilder: (context, index) {
        final event = data[index];
        return EventCardWidget(
          eventModel: event,

        );
      },
      separatorBuilder: (BuildContext context, int index) => const SizedBox(
        height: 8,
      ),
    ),
  );
}


