import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../../core/core.dart';
import '../../../../../core/helpers/hive_helper.dart';
import '../../../../../core/widgets/payment_required_widget.dart';
import '../../../../events/events.dart';
import '../../../../events/presentation/manager/controllers/event_controller.dart';
import '../../../../events/presentation/pages/events_screen.dart';
import '../../../../journal/data/repositories/jounral.dart';
import '../../../../journal/presentation/manager/controllers/journal_controller.dart';
import '../../../../journal/presentation/pages/journals_screen.dart';
import '../../../../lots/lots.dart';
import '../../../../lots/presentation/manager/controllers/lot_controller.dart';
import '../../../../reserves/presentation/manager/controllers/reserve_controller.dart';
import '../../../../reserves/presentation/pages/reserves_screen.dart';
import '../../../../reserves/reserves.dart';
import '../../../presentation/manager/controllers/home_controller.dart';

import '../../../data/models/user-project-payment-model.dart';
import '../../../home.dart';

class ProjectScreen extends StatelessWidget {
  const ProjectScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final HomeController controller = Get.find<HomeController>();

    final Map<String, dynamic> args = Get.arguments ?? {};
    final ProjectModel projectModel = args['projectModel'];

    final GlobalKey<ScaffoldState> scaffoldKey = GlobalKey<ScaffoldState>();
    return Scaffold(
      key: scaffoldKey,
      appBar: CustomAppBar(
        isMainMenu: true,
        scaffoldKey: scaffoldKey,
        title: projectModel.name ?? 'Project', // Use null-aware operator here
      ),
      backgroundColor: Colors.white,
      endDrawer: CustomDrawer(
        isMainDrawer: false,
        title: projectModel.name,
        idProject: projectModel.id,
      ),
      body: /** Obx(() {
        /**  final isPaid = controller.paymentStatusList.firstWhereOrNull((payment) =>
            payment.projectId == projectModel.id &&
            payment.month == DateTime.now().month &&
            payment.year == DateTime.now().year) !=
            null; **/
        const isPaid = true;
        return isPaid
            ? **/  Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildMenu(controller, projectModel),
                  // Ensure projectModel is not null
                  _buildSelectedScreen(controller),
                ],
              ),
          //  : PaymentRequiredScreen(projectModel: projectModel);
      // }),
      floatingActionButton: /**Obx(() {
        final hasAnyPaymentForProject =
            controller.paymentStatusList.firstWhereOrNull(
                  (payment) => payment.projectId == projectModel.id,
                ) !=
                null;

        if (!hasAnyPaymentForProject) return const SizedBox.shrink();
*/
         controller.selectedItem.value == 0
            ? const CustomFloatButton(
                slug: 'lot',
                name: 'Lot',
                path: AppRoutes.ADD_LOT,
              )
            : controller.selectedItem.value == 1
                ? const CustomFloatButton(
                    slug: 'event',
                    name: 'Évènement',
                    path: AppRoutes.ADD_EVENT,
                  )
                : controller.selectedItem.value == 2
                    ? const CustomFloatButton(
                        slug: 'reserve',
                        name: 'Réserve',
                        path: AppRoutes.ADD_RESERVE,
                      )
                    : controller.selectedItem.value == 3
                        ? const CustomFloatButton(
                            slug: 'journal',
                            name: 'Journal',
                            path: AppRoutes.JOURNAL_FORM,
                            //arguments: {'projectId': projectModel.id},
                          )
                        : const SizedBox.shrink()
      //}),
    );
  }

  Widget _buildMenu(HomeController controller, ProjectModel projectModel) =>
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Obx(() {
            final currentProject = controller.projectList.firstWhere(
              (p) => p.id == projectModel.id,
              orElse: () => projectModel,
            );
            return UserListWidget(
              userList: currentProject.userProjects
                      ?.map((e) => e.user)
                      .where((user) => user != null)
                      .toList() ??
                  [],
              onTap: () async {
                final result =
                    await Get.toNamed(AppRoutes.LIST_USER, arguments: {
                  'project': currentProject,
                  'listUsers': currentProject.userProjects
                          ?.map((e) => e.user)
                          .where((user) => user != null)
                          .toList() ??
                      [],
                });

                if (result == true) {
                  await controller.getAllProjects();
                }
              },
            );
          }),
          DetailsProjectWidget(
            projectModel: projectModel,
          ),
          MenuScrollWidget(
            menuItems: const [
              'Lots',
              'Évènements',
              'Réserves',
              'Journal',
            ],
            onItemSelected: (selectedIndex) {
              controller.selectedItem.value = selectedIndex;
            },
          ),
        ],
      );

  Widget _buildSelectedScreen(HomeController controller) => Obx(() {
        switch (controller.selectedItem.value) {
          case 0:
            if (!Get.isRegistered<LotController>()) {
              Get.put(LotController());
            }
            return const LotsScreen();
          case 1:
            final controller = Get.put(
              EventController(),
            );
            controller.listUsers = Get.find<HomeController>()
                    .projectModel
                    .userProjects
                    ?.map((e) => e.user)
                    .toList() ??
                [];
            controller.getAllActivityByProject(
                Get.find<HomeController>().selectedIdProject);

            controller.getAllEventsByIdProject(
                Get.find<HomeController>().selectedIdProject);
            return const EventsScreen();
          case 2:
            Get.put(ReserveController())
              ..projectId = Get.find<HomeController>().selectedIdProject
              ..getAllReserves();
            return const ReservesScreen();
          case 3:
            // Make sure JournalRepository is registered before using it

            Get.put(JournalController());

            final journalController = Get.find<JournalController>();
            journalController.projectId.value =
                Get.find<HomeController>().selectedIdProject;
            // Pass context to getAllJournals
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (Get.context != null) {
                journalController.getAllJournals();
              }
            });
            return const JournalsScreen();
          default:
            return const SizedBox.shrink(); // Handle default case
        }
      });
}
