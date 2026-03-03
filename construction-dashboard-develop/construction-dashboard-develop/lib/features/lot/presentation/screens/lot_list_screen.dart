import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/widgets/search_field_widget.dart';
import '../controllers/lot_controller.dart';
import '../widgets/lot_form_dialog.dart';
import '../widgets/lot_list_item.dart';
import '../widgets/affect_tasks_dialog.dart';
import '../../../../core/theme/app_colors.dart';

class LotListScreen extends StatefulWidget {
  const LotListScreen({Key? key}) : super(key: key);

  @override
  State<LotListScreen> createState() => _LotListScreenState();
}

class _LotListScreenState extends State<LotListScreen> with SingleTickerProviderStateMixin {
  late LotController controller;
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    controller = Get.find<LotController>();
    
    // Setup animations
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeIn),
    );
    _animationController.forward();
    
    // Load data when screen initializes
    WidgetsBinding.instance.addPostFrameCallback((_) {
      controller.fetchLots();
      controller.fetchTasks();
    });
  }
  
  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('lots'.tr),
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          // Refresh button
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'refresh'.tr,
            onPressed: () {
              // Add animation to refresh button
              controller.fetchLots();
              controller.fetchTasks();
            },
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          await controller.fetchLots();
          await controller.fetchTasks();
        },
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: Column(
            children: [
              // Search widget
              SearchFieldWidget(
                controller: controller.searchController,
                onChanged: (value) {
                  controller.searchLots(value);
                },
                hintText: 'search_lots'.tr,
              ),
              const SizedBox(height: 16),
              // Main content
              Expanded(
                child: FadeTransition(
                  opacity: _fadeAnimation,
                  child: Obx(() {
              if (controller.isLoading.value) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const CircularProgressIndicator(),
                      const SizedBox(height: 16),
                      Text(
                        'loading_lots'.tr,
                        style: TextStyle(color: Colors.grey[600]),
                      ),
                    ],
                  ),
                );
              }

              if (controller.errorMessage.value.isNotEmpty) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.error_outline, size: 64, color: Colors.red[300]),
                      const SizedBox(height: 16),
                      Text(
                        controller.errorMessage.value,
                        style: TextStyle(color: Colors.red[700]),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton.icon(
                        onPressed: () {
                          controller.fetchLots();
                          controller.fetchTasks();
                        },
                        icon: const Icon(Icons.refresh),
                        label: Text('retry'.tr),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.blue[700],
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }

              if (controller.lots.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.category_outlined,
                        size: 64,
                        color: Colors.grey[400],
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'no_lots'.tr,
                        style: TextStyle(fontSize: 18, color: Colors.grey[600]),
                      ),
                      const SizedBox(height: 24),
                      ElevatedButton.icon(
                        onPressed: () => _showCreateLotDialog(context),
                        icon: const Icon(Icons.add),
                        label: Text('add_lot'.tr),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.blue[700],
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }
              
              if (controller.filteredLots.isEmpty && controller.searchController.text.isNotEmpty) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.search_off,
                        size: 64,
                        color: Colors.grey[400],
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'no_results_found'.tr,
                        style: TextStyle(fontSize: 18, color: Colors.grey[600]),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'try_different_search'.tr,
                        style: TextStyle(color: Colors.grey[500]),
                      ),
                    ],
                  ),
                );
              }

              return Column(
                children: [
                  // Summary stats
                  Container(
                    margin: const EdgeInsets.only(bottom: 16),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.blue.shade50,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _buildStatItem(
                          Icons.category,
                          "Nombre de lots",
                          '${controller.filteredLots.length}',
                        ),
                        _buildStatItem(
                          Icons.task_alt,
                          "Nombre de tâches",
                          '${controller.tasks.length}',
                        ),
                      ],
                    ),
                  ),
                  
                  // Lots list
                  Expanded(
                    child: ListView.separated(
                      itemCount: controller.filteredLots.length,
                      separatorBuilder: (context, index) => const SizedBox(height: 8),
                      itemBuilder: (context, index) {
                        final lot = controller.filteredLots[index];
                        return Card(
                          elevation: 2,
                          margin: const EdgeInsets.symmetric(vertical: 4),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                          child: LotListItem(
                            lot: lot,
                            onEdit: () => _showEditLotDialog(context, lot.id!),
                            onDelete: () => _showDeleteConfirmation(context, lot.id!),
                            onAffectTasks: () => _showAffectTasksDialog(context, lot.id!, lot.name, lot.taskIds),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              );
            }),
          ),
        ),
      ]))),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showCreateLotDialog(context),
        backgroundColor: Colors.blue[700],
        tooltip: 'add_lot'.tr,
        icon: const Icon(Icons.add, color: Colors.white),
        label: Text('add_lot'.tr, style: const TextStyle(color: Colors.white)),
      ),
    );
  }

  Widget _buildStatItem(IconData icon, String label, String value) {
    return Column(
      children: [
        Icon(icon, color: Colors.blue[700], size: 28),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.blue[800],
          ),
        ),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: Colors.blue[700],
          ),
        ),
      ],
    );
  }

  void _showCreateLotDialog(BuildContext context) {
    controller.clearForm();
    showDialog(
      context: context,
      builder: (context) => LotFormDialog(
        isEditing: false,
        onSave: () async {
          return await controller.createLot();
        },
      ),
    );
  }

  void _showEditLotDialog(BuildContext context, int lotId) {
    final lot = controller.lots.firstWhere((l) => l.id == lotId);
    controller.setFormValues(lot);
    showDialog(
      context: context,
      builder: (context) => LotFormDialog(
        isEditing: true,
        onSave: () async {
          return await controller.updateLot(lot);
        },
      ),
    );
  }

  void _showAffectTasksDialog(BuildContext context, int lotId, String lotName, List<int> currentTaskIds) {
    showDialog(
      context: context,
      builder: (context) => AffectTasksDialog(
        lotId: lotId,
        lotName: lotName,
        currentTaskIds: currentTaskIds,
      ),
    );
  }

  void _showDeleteConfirmation(BuildContext context, int lotId) {
    final lot = controller.lots.firstWhere((l) => l.id == lotId);
    
    showDialog(
      context: context,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Icon(Icons.warning_amber_rounded, color: Colors.red[700], size: 28),
                  const SizedBox(width: 10),
                  Text(
                    'delete_lot'.tr,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Text(
                'confirm_delete_lot_name'.trParams({'name': lot.name}),
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 16),
              ),
              if (lot.taskIds.isNotEmpty) ...[
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.amber.shade50,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.amber.shade200),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.info_outline, color: Colors.amber[700]),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'delete_lot_warning'.trParams({'count': '${lot.taskIds.length}'}),
                          style: TextStyle(color: Colors.amber[900]),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: Text('cancel'.tr),
                    style: TextButton.styleFrom(
                      foregroundColor: Colors.grey[700],
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Obx(() => ElevatedButton.icon(
                    onPressed: controller.isLoading.value
                        ? null
                        : () async {
                            Navigator.of(context).pop();
                            final success = await controller.deleteLot(lotId);
                            if (success) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Row(
                                    children: [
                                      const Icon(Icons.check_circle, color: Colors.white),
                                      const SizedBox(width: 8),
                                      Text('lot_deleted'.tr),
                                    ],
                                  ),
                                  backgroundColor: Colors.green,
                                  behavior: SnackBarBehavior.floating,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  duration: const Duration(seconds: 2),
                                ),
                              );
                            } else {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Row(
                                    children: [
                                      const Icon(Icons.error_outline, color: Colors.white),
                                      const SizedBox(width: 8),
                                      Text('delete_failed'.tr),
                                    ],
                                  ),
                                  backgroundColor: Colors.red,
                                  behavior: SnackBarBehavior.floating,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                ),
                              );
                            }
                          },
                    icon: const Icon(Icons.delete),
                    label: Text('delete'.tr),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red[700],
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  )),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
