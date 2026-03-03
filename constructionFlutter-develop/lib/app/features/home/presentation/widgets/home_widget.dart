import 'package:constructionflutter/app/features/home/data/models/project.dart';
import 'package:constructionflutter/app/features/home/presentation/widgets/project_card.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/widgets/custom_loading_widget.dart';
import '../../../../core/widgets/empty_data_widget.dart';
import '../manager/controllers/home_controller.dart';

class HomeWidget extends StatelessWidget {
  const HomeWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<HomeController>();

    return controller.obx(
      (data) => _buildDataWidget(data!, controller),
      onLoading: const Center(child: LoadingWidget()),
      onEmpty: const Center(child: EmptyDataMessage(
        title: 'Aucun projet trouvé',
        subtitle: 'Veuillez ajouter un projet pour commencer votre travail.',
        imagePath: 'assets/images/project-cover.jpeg',
      )),
      onError: (error) => Center(child: Text(error!)),
    );
  }

  Widget _buildDataWidget(List<ProjectModel> data, HomeController controller) => RefreshIndicator(
    onRefresh: () async {
      await controller.getAllProjects();
    },
    child: ListView.separated(
      itemCount: data.length,
      itemBuilder: (context, index) {
        final project = data[index];
        return  CustomProjectCard(
          project: project,
          onDelete: () {
            controller.deleteProject(project.id!);
          },
          onUpdate: () {
            controller.projectModel = project;
            controller.updateRedirection();
          },
        );
      },
      separatorBuilder: (BuildContext context, int index) => const SizedBox(
        height: 8,
      ),
    ),
  );
}
