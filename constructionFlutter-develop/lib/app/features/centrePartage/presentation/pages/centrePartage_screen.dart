import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../config/app_colors.dart';
import '../../../../core/widgets/access_denied_widget.dart';
import '../../../../core/widgets/custom_appbar.dart';
import '../../../../core/widgets/custom_drawer.dart';
import '../../../../core/widgets/custom_loading_widget.dart';
import '../../../../core/widgets/empty_data_widget.dart';
import '../../../home/domain/services/permission_service.dart';
import '../../../home/presentation/manager/controllers/home_controller.dart';
import '../../data/models/gallery_model.dart';
import '../../data/models/taskControl_model.dart';
import '../manager/controllers/centrePartage_controller.dart';
import '../widgets/gallery_item_widget.dart';
import '../widgets/reference_item_widget.dart';

class CentrePartageScreen extends StatefulWidget {
  const CentrePartageScreen({super.key});

  @override
  State<CentrePartageScreen> createState() => _CentrePartageScreenState();
}

class _CentrePartageScreenState extends State<CentrePartageScreen> with SingleTickerProviderStateMixin {
  final GlobalKey<ScaffoldState> scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  void initState() {
    super.initState();
  }
  
  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<CentrePartageController>();

    return Scaffold(
      key: scaffoldKey,
      appBar: CustomAppBar(
        title: 'Centre de Partage',
        scaffoldKey: scaffoldKey,
      ),
      drawer: CustomDrawer(),
      body:

                Obx(() {
                  if (controller.referenceList.isEmpty) {
                    return const Center(
                      child: EmptyDataMessage(
                        title: 'Aucune référence trouvée.',
                      ),
                    );
                  }
                  return _buildReferenceWidget(controller.referenceList);
                }));

  }


  Widget _buildReferenceWidget(List<ControlTaskModel> data) => Padding(
        padding: const EdgeInsets.all(10.0),
        child: ListView.builder(
          itemCount: data.length,
          itemBuilder: (context, index) {
            final referenceItem = data[index];
            return ReferenceItemWidget(
              referenceItem: referenceItem,
              onTap: () {
                // Navigate to reference detail view
                Get.toNamed('/reference-detail', arguments: referenceItem);
              },
            );
          },
        ),
      );
}
