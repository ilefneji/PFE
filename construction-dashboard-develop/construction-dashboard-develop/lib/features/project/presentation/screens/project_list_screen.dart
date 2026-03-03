import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/widgets/search_field_widget.dart';
import '../../data/models/project_model.dart';
import '../controllers/project_controller.dart';

class ProjectListScreen extends StatelessWidget {
  const ProjectListScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final ProjectController controller = Get.put(ProjectController());

    return Scaffold(
      appBar: AppBar(
        title: const Text('Projects'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => controller.getAllProjects(),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: SearchFieldWidget(
              controller: controller.searchController,
              onChanged: (value) {
                controller.searchProjects(value);
              },
              hintText: 'search_projects'.tr,
            ),
          ),
          Expanded(
            child: Obx(() {
              if (controller.isLoading.value) {
                return const Center(child: CircularProgressIndicator());
              }
      
              if (controller.hasError.value) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text(
                        'Error loading projects',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 8),
                      Text(controller.error.value),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: () => controller.getAllProjects(),
                        child: const Text('Retry'),
                      ),
                    ],
                  ),
                );
              }
      
              if (controller.projects.isEmpty) {
                return const Center(
                  child: Text(
                    'No projects found',
                    style: TextStyle(fontSize: 18),
                  ),
                );
              }
              
              if (controller.filteredProjects.isEmpty && controller.searchController.text.isNotEmpty) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.search_off,
                        size: 64,
                        color: Colors.grey,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'no_results_found'.tr,
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'try_different_search'.tr,
                        style: TextStyle(color: Colors.grey),
                      ),
                    ],
                  ),
                );
              }

        return ListView.builder(
          itemCount: controller.filteredProjects.length,
          itemBuilder: (context, index) {
            final project = controller.filteredProjects[index];
            return ProjectCard(
              project: project,
              onGenerateCode: () => _showGenerateCodeDialog(context, project),
            );
          },
        );
            }),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          // Navigate to create project screen
          // Get.toNamed('/projects/create');
        },
        child: const Icon(Icons.add),
        tooltip: 'Create Project',
      ),
    );
  }

  void _showGenerateCodeDialog(BuildContext context, ProjectModel project) {
    final TextEditingController numberOfMembersController = TextEditingController();
    final ProjectController controller = Get.find<ProjectController>();

    Get.dialog(
      AlertDialog(
        title: const Text('Generate Subscription Code'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Project: ${project.name}'),
            const SizedBox(height: 16),
            TextField(
              controller: numberOfMembersController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Number of Members',
                hintText: 'Enter number of members',
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('Cancel'),
          ),
          Obx(() {
            return ElevatedButton(
              onPressed: controller.isGeneratingCode.value
                  ? null
                  : () async {
                      if (numberOfMembersController.text.isEmpty) {
                        Get.snackbar(
                          'Error',
                          'Please enter number of members',
                          snackPosition: SnackPosition.BOTTOM,
                        );
                        return;
                      }

                      final numberOfMembers = int.tryParse(numberOfMembersController.text);
                      if (numberOfMembers == null || numberOfMembers <= 0) {
                        Get.snackbar(
                          'Error',
                          'Please enter a valid number of members',
                          snackPosition: SnackPosition.BOTTOM,
                        );
                        return;
                      }

                      final code = await controller.generateSubscriptionCode(
                        projectId: project.id,
                        numberOfMembers: numberOfMembers,
                      );

                      if (code != null) {
                        Get.back();
                        _showCodeGeneratedDialog(context, code.code);
                      }
                    },
              child: controller.isGeneratingCode.value
                  ? const CircularProgressIndicator(
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                    )
                  : const Text('Generate'),
            );
          }),
        ],
      ),
    );
  }

  void _showCodeGeneratedDialog(BuildContext context, String code) {
    Get.dialog(
      AlertDialog(
        title: const Text('Subscription Code Generated'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Your subscription code:'),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.grey[200],
                borderRadius: BorderRadius.circular(8),
              ),
              child: SelectableText(
                code,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }
}

class ProjectCard extends StatelessWidget {
  final ProjectModel project;
  final VoidCallback onGenerateCode;

  const ProjectCard({
    super.key,
    required this.project,
    required this.onGenerateCode,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    project.name,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              project.description,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),

            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                OutlinedButton.icon(
                  onPressed: onGenerateCode,
                  icon: const Icon(Icons.qr_code),
                  label: const Text('Generate Code'),
                ),
                const SizedBox(width: 8),
                ElevatedButton.icon(
                  onPressed: () {
                    // Navigate to project details
                    // Get.toNamed('/projects/${project.id}');
                  },
                  icon: const Icon(Icons.visibility),
                  label: const Text('View'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusChip(String status) {
    Color color;
    switch (status.toLowerCase()) {
      case 'active':
        color = Colors.green;
        break;
      case 'pending':
        color = Colors.orange;
        break;
      case 'completed':
        color = Colors.blue;
        break;
      case 'cancelled':
        color = Colors.red;
        break;
      default:
        color = Colors.grey;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.2),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color),
      ),
      child: Text(
        status,
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }
}
