
/**
class SectionScreen extends StatelessWidget {
  final PVController controller = Get.put(PVController());
  final GlobalKey<ScaffoldState> scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: CustomAppBar(
          backButtonCallback: () {
            Navigator.pop(context, controller.getSectionModel());
          },
          scaffoldKey: scaffoldKey,
        ),
        body: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CustomInputField(
                controller: controller.titleController,
                label: 'Titre',
                hintText: 'Titre du PV',
              ),
              const SizedBox(height: 10),
              Expanded(
                child: Obx(() => ListView(
                      children: [
                        for (var descController in controller.descriptionControllers)
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 8.0),
                            child: CustomInputField(
                              controller: descController,
                              label: 'Description',
                              hintText: 'Description',
                            ),
                          ),
                        for (var activityWidget in controller.activityControllers)
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 8.0),
                            child: activityWidget,
                          ),
                        for (var reserveWidget in controller.reserveControllers)
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 8.0),
                            child: CustomInputField(
                              controller: reserveWidget,
                              label: 'Description',
                              hintText: 'Description',
                            ),
                          ),
                      ],
                    )),
              ),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  CustomButton(
                    color: AppColors.primaryColor,
                    onPressed: controller.addDescription,
                    title: 'Description',
                    width: 125,
                    borderRadius: BorderRadius.circular(35),
                    icon: Icons.add,
                  ),
                  CustomButton(
                    color: AppColors.primaryColor,
                    onPressed: controller.addActivity,
                    title: 'Activité',
                    width: 100,
                    borderRadius: BorderRadius.circular(35),
                    icon: Icons.add,
                  ),
                  CustomButton(
                    color: AppColors.primaryColor,
                    onPressed: controller.addReserve,
                    title: 'Reserve',
                    width: 100,
                    borderRadius: BorderRadius.circular(35),
                    icon: Icons.add,
                  ),
                ],
              ),
            ],
          ),
        ),
      );
}
**/