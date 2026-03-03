import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../config/config.dart';
import '../manager/controllers/user_controller.dart';

class UserInformationWidget extends StatefulWidget {
  UserInformationWidget({
    Key? key,
  }) : super(key: key);

  @override
  _UserInformationWidgetState createState() => _UserInformationWidgetState();
}

class _UserInformationWidgetState extends State<UserInformationWidget> {
  final UserController controller = Get.find<UserController>(); // Initialize your controller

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
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(
          title: Text(
            "Droit d'utilisation",
            style: AppTextStyles.customFileListViewStyle.copyWith(
              fontSize: 14,
            ),
          ),
          centerTitle: true,
        ),
        body: SizedBox(
          height: MediaQuery.of(context).size.height,
          width: MediaQuery.of(context).size.width,
          child: Padding(
            padding: const EdgeInsets.only(right: 16.0, left: 16.0),
            child: ListView.builder(
              itemCount: names.length,
              itemBuilder: (context, index) {
                final String name = names[index];
                final String slug = slugs[index];
                final optionsForItem = controller.optionsMap[name] ?? {};
                final int selectedCount = slug == 'document'
                    ? optionsForItem.entries
                        .where((e) => e.value && (e.key == 'read' || e.key == 'create' || e.key == 'download'))
                        .length
                    : optionsForItem.values.where((element) => element).length;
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
        ),
      );
}

class SelectedOptionsScreen extends StatefulWidget {
  final String name;
  final String slug;
  final Map<String, bool> selectedOptions;
  final Function(Map<String, bool>) updateOptions;
  final UserController controller; // Add your controller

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
      // For Documents, "download" is UI-only; don't add a backend slug
      final isDocumentDownload =
          widget.slug == 'document' && permissionSlug.endsWith('_download');
      if (!isDocumentDownload) {
        widget.controller.addSlug(permissionSlug);
      }
      
      // Auto-check read permission if any permission is selected
      if (permissionSlug != '${widget.slug.toLowerCase()}_read' && !(updatedOptions['read'] ?? false)) {
        updatedOptions['read'] = true;
        widget.updateOptions(updatedOptions);
        widget.controller.addSlug('${widget.slug.toLowerCase()}_read');
      }
      
      // Auto-check write permission for non-document categories only
      if (widget.slug != 'document') {
        if ((permissionSlug.endsWith('_create') || 
             permissionSlug.endsWith('_update') || 
             permissionSlug.endsWith('_delete')) && 
             !(updatedOptions['write'] ?? false)) {
          updatedOptions['write'] = true;
          widget.updateOptions(updatedOptions);
          widget.controller.addSlug('${widget.slug.toLowerCase()}_write');
        }
      }

      // For Documents, ensure 'create' also grants 'update' for gating
      if (widget.slug == 'document' && permissionSlug.endsWith('_create')) {
        if (!(updatedOptions['update'] ?? false)) {
          updatedOptions['update'] = true;
          widget.updateOptions(updatedOptions);
        }
        widget.controller.addSlug('${widget.slug.toLowerCase()}_update');
        // Also add alternate slug form used by FAB permission checks
        widget.controller.addSlug('create_${widget.slug.toLowerCase()}');
      }
    } else {
      // For Documents, "download" is UI-only; nothing to remove from backend slugs
      final isDocumentDownload =
          widget.slug == 'document' && permissionSlug.endsWith('_download');
      if (!isDocumentDownload) {
        widget.controller.removeSlug(permissionSlug);
      }
      
      // If all permissions are deselected, uncheck read and write
      if (permissionSlug.endsWith('_read')) {
        // If read is unchecked, uncheck all other permissions
        updatedOptions.forEach((key, _) {
          updatedOptions[key] = false;
          widget.controller.removeSlug('${widget.slug.toLowerCase()}_$key');
        });
        widget.updateOptions(updatedOptions);
        // For Documents, also remove the alternate create slug
        if (widget.slug == 'document') {
          widget.controller.removeSlug('create_${widget.slug.toLowerCase()}');
        }
      }

      // For Documents, if 'create' is deselected, also remove the implicit 'update'
      if (widget.slug == 'document' && permissionSlug.endsWith('_create')) {
        if (updatedOptions['update'] ?? false) {
          updatedOptions['update'] = false;
          widget.updateOptions(updatedOptions);
        }
        widget.controller.removeSlug('${widget.slug.toLowerCase()}_update');
        // And remove alternate slug form used by FAB permission checks
        widget.controller.removeSlug('create_${widget.slug.toLowerCase()}');
      }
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
              if (widget.slug == 'document') ...[
                buildOptionRow('Voir uniquement', 'read'),
                buildOptionRow('Création', 'create'),
                buildOptionRow('Téléchargement', 'download'),
              ] else ...[
                const SizedBox(height: 16),
                buildOptionRow('Voir uniquement', 'read'),
                buildOptionRow('Création', 'create'),
                buildOptionRow('Modification', 'update'),
                buildOptionRow('Suppression', 'delete'),
              ],
              const SizedBox(height: 16),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12.0),
                child: Text(
                  'Note: "Voir uniquement" est automatiquement activé si d\'autres permissions sont sélectionnées.',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[600],
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ),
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
          if (slug == 'read' && (updatedOptions[slug] ?? false) &&
              ((updatedOptions['create'] ?? false) || (updatedOptions['update'] ?? false) || (updatedOptions['delete'] ?? false)))
            Padding(
              padding: const EdgeInsets.only(left: 8.0),
              child: Text(
                '(Auto)',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey[600],
                  fontStyle: FontStyle.italic,
                ),
              ),
            ),
          if (slug == 'write' && (updatedOptions[slug] ?? false) && 
              ((updatedOptions['create'] ?? false) || (updatedOptions['update'] ?? false) || (updatedOptions['delete'] ?? false)))
            Padding(
              padding: const EdgeInsets.only(left: 8.0),
              child: Text(
                '(Auto)',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey[600],
                  fontStyle: FontStyle.italic,
                ),
              ),
            ),
        ],
      );
}
