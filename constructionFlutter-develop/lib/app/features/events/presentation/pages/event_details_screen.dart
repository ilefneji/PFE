import 'package:constructionflutter/app/features/events/presentation/pages/process_verbal/proces_verbal_screen.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/routes/app_routes.dart';
import '../../../../core/widgets/custom_appbar.dart';
import '../../../../core/widgets/custom_drawer.dart';
import '../../../../core/widgets/custom_float_button.dart';
import '../../../../core/widgets/list_users_avatar_widget.dart';
import '../../../../core/widgets/scroll_menu.dart';
import '../../../home/presentation/manager/controllers/home_controller.dart';
import '../../data/models/event_model.dart';
import '../manager/controllers/event_controller.dart';
import '../manager/controllers/pv_controller.dart';
import '../manager/controllers/rapport_event_controller.dart';
import 'apercu_screen.dart';
import 'contol_rapport/event_rapport_screen.dart';

class EventDetailScreen extends StatefulWidget {
  const EventDetailScreen({super.key});

  @override
  State<EventDetailScreen> createState() => _EventDetailScreenState();
}

class _EventDetailScreenState extends State<EventDetailScreen> {
  late EventController controller;
  bool isLoading = true;
  
  @override
  void initState() {
    super.initState();
    controller = Get.find<EventController>();
    
    // Ensure currentEventModel is initialized
    if (controller.currentEventModel.value == null) {
      controller.currentEventModel.value = EventModel();
    }
    
    // Get arguments safely
    final Map<String, dynamic> args = Get.arguments ?? {};
    
    // Try to get event model from arguments
    final eventModelFromArgs = args['eventModel'];
    
    // Store the event model in the controller if it exists
    if (eventModelFromArgs != null) {
      controller.currentEventModel.value = eventModelFromArgs;
      setState(() {
        isLoading = false;
      });
    }
    // If we have an eventId but no model, try to fetch it
    else if (args['eventId'] != null) {
      _loadEventById(args['eventId']);
    } else {
      // No need to load, we already have the model or nothing to load
      setState(() {
        isLoading = false;
      });
    }
  }
  
  Future<void> _loadEventById(int eventId) async {
    try {
      final event = await controller.getEventById(eventId, context);
      
      // If the event is null, create a default empty one to avoid errors
      if (event == null && controller.currentEventModel.value == null) {
        controller.currentEventModel.value = EventModel();
      }
      
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    } catch (e) {
      // On error, ensure we have at least an empty model
      if (controller.currentEventModel.value == null) {
        controller.currentEventModel.value = EventModel();
      }
      
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final GlobalKey<ScaffoldState> scaffoldKey = GlobalKey<ScaffoldState>();
    
    if (isLoading) {
      return Scaffold(
        appBar: AppBar(title: const Text('Chargement...')),
        body: const Center(child: CircularProgressIndicator()),
      );
    }
    
    // Use Obx to reactively rebuild when currentEventModel changes
    return Obx(() {
      final eventModel = controller.currentEventModel.value;
      
      // If eventModel is still null after loading, show error
      if (eventModel == null) {
        return Scaffold(
          appBar: AppBar(title: const Text('Erreur')),
          body: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text('Impossible de charger les détails de l\'événement'),
                const SizedBox(height: 20),
                ElevatedButton(
                  onPressed: () => Get.back(),
                  child: const Text('Retour'),
                ),
              ],
            ),
          ),
        );
      }
      
      // Now we can safely use eventModel as it's not null
      return Scaffold(
        key: scaffoldKey,
        appBar: CustomAppBar(
          isMainMenu: true,
          scaffoldKey: scaffoldKey,
          title: eventModel.name ?? '', // Use null-aware operator here
        ),
        backgroundColor: Colors.white,
        endDrawer: CustomDrawer(
          isMainDrawer: false,
          title: eventModel.name,
        ),
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildMenu(controller, eventModel), // Menu section
            Expanded(
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                child: Container(
                  width: double.infinity,
                  constraints: BoxConstraints(
                    minHeight: MediaQuery.of(context).size.height -
                        200, // Adjust this value based on your UI
                  ),
                  child: _buildSelectedScreen(controller, eventModel),
                ),
              ),
            ),
          ],
        ),
        floatingActionButton: Obx(
          () => controller.selectedItem.value == 1
              ? const CustomFloatButton(
                  slug: 're',
                  name: 'Rapport de contrôle',
                  path: AppRoutes.ADD_RE,
                )
              : controller.selectedItem.value == 2
                  ? const CustomFloatButton(
                      slug: 'pv',
                      name: 'Procès Verbal',
                      path: AppRoutes.ADD_PV,
                    )
                  : const SizedBox.shrink(),
        ),
      );
    });
  }

  Widget _buildMenu(EventController controller, EventModel eventModel) => 
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          UserListWidget(

  userList: Get.find<HomeController>().projectModel.userProjects
                    ?.map((e) => e.user)
                    .where((user) => user != null)
                    .toList() ??
                [],
            onTap: () {
         /**     Get.toNamed(AppRoutes.LIST_USER, arguments: {
                'project': eventModel,
                'listUsers': eventModel.eventUsers
                        ?.map((e) => e.user)
                        .where((user) => user != null)
                        .toList() ??
                    [],
              }); **/
            },
          ),
          /* DetailsProjectWidget(
        projectModel: projectModel,
      ), */
          MenuScrollWidget(
            menuItems: const [
              'Aperçu',
              'Rapport de contrôle',
              'Procès Verbal',
            ],
            onItemSelected: (selectedIndex) {
              controller.selectedItem.value = selectedIndex;
            },
          ),
        ],
      );

  Widget _buildSelectedScreen(
          EventController controller, EventModel eventModel) =>
      Obx(() {
        switch (controller.selectedItem.value) {
          case 0:
            return EventPreviewScreen(eventModel: eventModel);
          case 1:
            // Safely check if activities list exists and is not empty before accessing first element
            final eventRapportController = Get.find<RapportEventController>();
            if (eventModel.activities != null &&
                eventModel.activities!.isNotEmpty) {
              eventRapportController.activityElement =
                  eventModel.activities!.first;
            } else {
              // Handle the case when activities is null or empty
              eventRapportController.activityElement = null;
            }

            eventRapportController.getAllPvByEventId();
            return EventRapportScreen(eventModel: eventModel);
          case 2:
            final pvController = Get.find<PVController>();
            pvController.getAllPvByEventId();
            return ProcesVerbalScreen(eventModel: eventModel);
          default:
            return const SizedBox.shrink(); // Handle default case
        }
      });
}
