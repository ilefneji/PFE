import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../../config/config.dart';
import '../../../../../core/core.dart';
import '../../../data/models/planning.dart';
import '../../../home.dart';
import '../../widgets/add_planing_widget.dart';

class AddPlanningScreen extends StatelessWidget {
  const AddPlanningScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final Planning plan = Get.arguments as Planning; // Retrieve the argument
    final GlobalKey<ScaffoldState> scaffoldKey = GlobalKey<ScaffoldState>();
    final TextEditingController controller = TextEditingController(text: plan.name); // Initialize controller with the received plan

    return Scaffold(
      key: scaffoldKey,
      appBar: CustomAppBar(
        scaffoldKey: scaffoldKey,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 8.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Créer un nouveau projet.',
                style: AppTextStyles.stepWidgetStyle.copyWith(fontSize: 18),
              ),
              const SizedBox(height: 7.0),
              Text(
                '${LanguageGlobalVar.STEP.tr} 3 :',
                style: AppTextStyles.stepWidgetStyle.copyWith(fontSize: 16),
              ),
              const SizedBox(height: 4),
              Text(
                'Ajouter ou modifier le programme de base',
                style: AppTextStyles.stepWidgetStyle.copyWith(
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 9),
              UploadContainer(
                text: 'Ajouter Annexe',
                context: context,
                icon: const Icon(
                  Icons.add,
                  size: 20,
                  color: AppColors.primaryColor,
                ),
                onPick: (file) => Get.find<HomeController>().uploadFile(file, context, id: plan.id),
              ),
              SizedBox(height: 9),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: CustomInputField(
                      controller: controller, // Use the controller directly
                      enabled: false,
                      hintText: '',
                    ),
                  ),
                  const SizedBox(
                    width: 5,
                  ),
                  Container(
                    decoration: const BoxDecoration(
                      color: AppColors.primaryColor,
                      borderRadius: BorderRadius.all(Radius.circular(AppBorderRadius.small)),
                    ),
                    height: 29,
                    width: 35,
                    child: const Icon(
                      Icons.attach_file,
                      color: Colors.white,
                      size: 20,
                    ),
                  ),
                ],
              ),
              AddPlanningWidget(plannings: Get.find<HomeController>().planningList, id: plan.id, isAnnexe: true, onTap: (planning) {  },),
              CustomButton(
                onPressed: () {
                  Navigator.pop(context);
                },
                title: 'Enregistrer',
                width: MediaQuery.of(context).size.width,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
