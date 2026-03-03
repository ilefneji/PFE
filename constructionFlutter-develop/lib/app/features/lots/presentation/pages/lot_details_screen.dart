import 'package:constructionflutter/app/features/home/data/models/project.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/routes/app_routes.dart';
import '../../../../core/widgets/custom_appbar.dart';
import '../../../../core/widgets/custom_drawer.dart';
import '../../../../core/widgets/custom_float_button.dart';
import '../../../../core/widgets/detail_project_widget.dart';
import '../../../../core/widgets/list_users_avatar_widget.dart';
import '../../../../core/widgets/scroll_menu.dart';
import '../../../activity/presentation/manager/controllers/activity_controller.dart';
import '../../../activity/presentation/pages/activity_screen.dart';
import '../../../events/presentation/manager/controllers/event_controller.dart';
import '../../../events/presentation/pages/events_screen.dart';
import '../../../home/presentation/manager/controllers/home_controller.dart';
import '../../../reserves/presentation/manager/controllers/reserve_controller.dart';
import '../../../reserves/presentation/pages/reserves_screen.dart';
import '../../data/models/lot_model.dart';
import '../manager/controllers/lot_controller.dart';

class LotDetailScreen extends StatelessWidget {
  const LotDetailScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final LotController controller = Get.find<LotController>();

    final Map<String, dynamic> args = Get.arguments ?? {};
    final LotModel lotModel = args['lotModel'];

    controller.lot.value = lotModel;

    final GlobalKey<ScaffoldState> scaffoldKey = GlobalKey<ScaffoldState>();
    return Scaffold(
      key: scaffoldKey,
      appBar: CustomAppBar(
        isMainMenu: true,
        scaffoldKey: scaffoldKey,
        title: lotModel.name ?? 'Project', // Use null-aware operator here
      ),
      backgroundColor: Colors.white,
      endDrawer: CustomDrawer(
        isMainDrawer: false,
        title: lotModel.name,
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildMenu(controller, lotModel), // Ensure projectModel is not null
          _buildSelectedScreen(controller, lotModel),
        ],
      ),
      floatingActionButton: Obx(
        () => controller.selectedItem.value == 0
            ? const CustomFloatButton(
                slug: 'activity',
                name: 'Activité',
                path: AppRoutes.ADD_ACTIVITY,
              )
            : controller.selectedItem.value == 1
                ? CustomFloatButton(
                    slug: 'event',
                    name: 'Évènement',
                    path: AppRoutes.ADD_EVENT,
                    onNavigateBack: (result) async {
                      if (result == true) {
                        final eventController = Get.find<EventController>();
                        await eventController
                            .getAllEventsByIdProject(lotModel.id ?? 0);
                      }
                    },
                  )
                : controller.selectedItem.value == 2
                    ? const CustomFloatButton(
                      slug: 'reserve',
                      name: 'Réserve',
                        path: AppRoutes.ADD_RESERVE,
                      )
                    : const SizedBox.shrink(),
      ),
    );
  }

  Widget _buildMenu(LotController controller, LotModel lotModel) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Obx(() {
            final users = controller.lot.value.userProjects
                    ?.map((e) => e.user)
                    .where((user) => user != null)
                    .toList() ??
                [];

            return UserListWidget(
              userList: users,
              onTap: () async {
                final result =
                    await Get.toNamed(AppRoutes.LIST_USER_LOT, arguments: {
                  'lot': controller.lot.value,
                  'listUsers': users,
                });

                if (result == true) {
                  await controller.getAllLot();
                  // Find and update the current lot
                  final updatedLot = controller.lotList.firstWhere(
                    (lot) => lot.id == controller.lot.value.id,
                    orElse: () => controller.lot.value,
                  );
                  controller.lot.value = updatedLot;
                }
              },
            );
          }),
          DetailsProjectWidget(
              lotModel : lotModel, // Ensure lotModel is not null
          ),
          MenuScrollWidget(
            menuItems: const [
              'Activités',
              'Évènements',
              'Réserves',
            ],
            onItemSelected: (selectedIndex) {
              controller.selectedItem.value = selectedIndex;
            },
          ),
        ],
      );

  Widget _buildSelectedScreen(LotController controller, LotModel lotModel) =>
      Obx(() {
        switch (controller.selectedItem.value) {
          case 0:
            Get.lazyPut<ActivityController>(() => ActivityController());
            final controller = Get.find<ActivityController>();
            controller.listSelectUsers = lotModel.userProjects
                    ?.map((e) => e.user)
                    .where((user) => user != null)
                    .toList() ??
                [];
            controller.getAllTasks();
            controller.getAllActivities();
            return const ActivityScreen();
          case 1:
            Get.lazyPut<EventController>(() => EventController());
            final controller = Get.find<EventController>();
            controller.listUsers =
                lotModel.userProjects?.map((e) => e.user).toList() ?? [];

            controller.getAllActivityByProject(lotModel.id ?? 0);
            controller.getAllEventsByIdProject(lotModel.id ?? 0);
            return const EventsScreen();
          case 2:
            Get.put(ReserveController())
              ..projectId = lotModel.id ?? 0
              ..getAllReserves();
            return const ReservesScreen();
          default:
            return const SizedBox.shrink(); // Handle default case
        }
      });
}
