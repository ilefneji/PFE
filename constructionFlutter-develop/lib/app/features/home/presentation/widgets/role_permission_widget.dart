import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../config/config.dart';
import '../manager/controllers/role_controller.dart';

class UserRoleWidget extends StatefulWidget {
  const UserRoleWidget({
    super.key,
  });

  @override
  _UserRoleWidgetState createState() => _UserRoleWidgetState();
}

class _UserRoleWidgetState extends State<UserRoleWidget> {
  final RoleController controller = Get.find<RoleController>(); // Initialize your controller

  final List<String> names = [
    'Lot',
    'Plans',
    'Activité',
    'Gestion des utilisateurs',
    'Rapport de contrôle',
    'Procés Verbal',
    'Réserves',
    'Evénements',
    'Documents',
    // Add more names as needed
  ];
  final List<String> slugs = [
    'lot',
    'zone',
    'activity',
    'user_management',
    'cr',
    'pv',
    'reserve',
    'event',
    'document',
    // Add more slugs as needed
  ];

  @override
  Widget build(BuildContext context) => SizedBox(
        height: MediaQuery.of(context).size.height,
        width: MediaQuery.of(context).size.width,
        child: Padding(
          padding: const EdgeInsets.only(right: 16.0, left: 16.0),
          child: ListView.builder(
            itemCount: names.length,
            itemBuilder: (context, index) {
              final String name = names[index];
              final String slug = slugs[index];
              final int selectedCount = controller.optionsMap[name]?.values.where((element) => element).length ?? 0;
              return ListTile(
                contentPadding: EdgeInsets.zero,
                title: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      name,
                      style: AppTextStyles.customFileListViewStyle.copyWith(
                        fontSize: 13,
                      ),
                    ),
                    Container(
                      height: 20,
                      width: 20,
                      decoration: const BoxDecoration(
                        color: AppColors.primaryColor,
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: Text(
                          selectedCount.toString(),
                          style: AppTextStyles.customFileListViewStyle.copyWith(
                            color: Colors.white,
                            fontSize: 10,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                trailing: const Icon(Icons.chevron_right),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => SelectedOptionsScreen(
                        name: name,
                        slug: slug,
                        selectedOptions: controller.optionsMap[name] ?? {},
                        updateOptions: (updatedOptions) {
                          setState(() {
                            controller.optionsMap[name] = updatedOptions;
                          });
                        },
                        controller: controller, // Pass your controller
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ),
      );
}

class SelectedOptionsScreen extends StatefulWidget {
  final String name;
  final String slug;
  final Map<String, bool> selectedOptions;
  final Function(Map<String, bool>) updateOptions;
  final RoleController controller; // Add your controller

  const SelectedOptionsScreen({
    required this.name,
    required this.slug,
    required this.selectedOptions,
    required this.updateOptions,
    required this.controller,
    super.key,
  });

  @override
  SelectedOptionsScreenState createState() => SelectedOptionsScreenState();
}

class SelectedOptionsScreenState extends State<SelectedOptionsScreen> {
  late Map<String, bool> updatedOptions;

  @override
  void initState() {
    super.initState();
    updatedOptions = Map.from(widget.selectedOptions);
  }

  // Update the list of slugs when a permission is selected or deselected
  void updateSlugs(String permissionSlug, bool value) {
    if (value) {
      widget.controller.addSlug(permissionSlug);
    } else {
      widget.controller.removeSlug(permissionSlug);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(
          title: Text(
            widget.name,
            style: AppTextStyles.customFileListViewStyle.copyWith(
              fontSize: 14,
            ),
          ),
          centerTitle: true,
        ),
        body: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              buildOptionRow('Voir uniquement', 'read'),
              buildOptionRow('Création', 'create'),
              buildOptionRow('Modification', 'update'),
              buildOptionRow('Suppression', 'delete'),
            ],
          ),
        ),
      );

  Widget buildOptionRow(String title, String slug) => Row(
        children: [
          Checkbox(
            value: updatedOptions[slug] ?? false,
            onChanged: (value) {
              setState(() {
                updatedOptions[slug] = value!;
                widget.updateOptions(updatedOptions);
                updateSlugs('${widget.slug.toLowerCase()}_$slug', value); // Update the list of slugs
              });
            },
          ),
          Text(title),
        ],
      );
}
