import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';
import '../../../organization/presentation/controllers/organization_controller.dart';
import '../../../config/presentation/controllers/config_controller.dart';
import '../../../search/presentation/controllers/search_controller.dart';
import '../../../search/presentation/widgets/search_bar_widget.dart';
import '../controllers/stats_controller.dart';
import '../../../../core/theme/app_colors.dart';

class DashboardPage extends StatelessWidget {
  const DashboardPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final authController = Get.find<AuthController>();
    final organizationController = Get.find<OrganizationController>();
    final statsController = Get.put(StatsController());
    final configController = Get.put(ConfigController(Get.find()));
    final searchController = Get.find<GlobalSearchController>();

    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      body: Row(
        children: [
          // Modern Sidebar
          Container(
            width: 260,
            color: AppColors.white,
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.all(20),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: AppColors.primaryColor,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(
                          Icons.construction,
                          size: 24,
                          color: AppColors.white,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        'Project PI',
                        style: GoogleFonts.inter(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ],
                  ),
                ),
                const Divider(height: 1),
                const SizedBox(height: 16),
                ListTile(
                  leading: const Icon(Icons.dashboard_outlined),
                  title: Text('dashboard'.tr),
                  selected: true,
                  onTap: () {
                    // Already on dashboard
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.business_outlined),
                  title: Text('organizations'.tr),
                  onTap: () {
                    Get.toNamed('/organizations');
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.settings),
                  title: Text('configuration'.tr),
                  onTap: () {
                   Get.toNamed('/config');
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.list),
                  title: Text('subscriptions'.tr),
                  onTap: () {
                    Get.toNamed('/config/subscriptions');
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.assignment),
                  title: Text('tasks'.tr),
                  onTap: () {
                    Get.toNamed('/tasks');
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.check_circle_outline),
                  title: Text('task_controls'.tr),
                  onTap: () {
                    Get.toNamed('/task-controls');
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.people),
                  title: Text('users'.tr),
                  onTap: () {
                    Get.toNamed('/users');
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.folder_outlined),
                  title: Text('projects'.tr),
                  onTap: () {
                    Get.toNamed('/projects');
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.category_outlined),
                  title: Text('lots'.tr),
                  onTap: () {
                    Get.toNamed('/lots');
                  },
                ),
                
                /**
                ListTile(
                  leading: const Icon(Icons.people_outline),
                  title: Text('teams'.tr),
                  onTap: () {
                    // TODO: Navigate to teams
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.settings_outlined),
                  title: Text('settings'.tr),
                  onTap: () {
                    // TODO: Navigate to settings
                  },
                ),**/
                const Spacer(),
                const Divider(height: 1),
                Obx(() => _buildUserProfile(
                      name: '${authController.currentUser?.value?.firstname ?? ''} ${authController.currentUser?.value?.lastname ?? ''}',
                      email: authController.currentUser?.value?.email ?? '',
                      onLogout: () => authController.logout(),
                    )),
                const SizedBox(height: 16),
              ],
            ),
          ),
          // Main content
          Expanded(
            child: Column(
              children: [
                // Modern App Bar
                Container(
                  height: 80,
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 10,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            'welcome'.tr,
                            style: GoogleFonts.inter(
                              fontSize: 14,
                              color: AppColors.textSecondary,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Obx(() => Text(
                                '${authController.currentUser?.value?.firstname ?? ''} ${authController.currentUser?.value?.lastname ?? ''}',
                                style: GoogleFonts.inter(
                                  fontSize: 20,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.textPrimary,
                                ),
                              )),
                        ],
                      ),
                      const Spacer(),
                      // Search Bar Widget
                      SearchBarWidget(
                        searchController: searchController,
                      ),
                      const SizedBox(width: 16),
                      // Search Button
                      IconButton(
                        icon: const Icon(Icons.search),
                        onPressed: () {
                          if (searchController.searchQuery.value.isNotEmpty) {
                            Get.toNamed('/search');
                          }
                        },
                        tooltip: 'search'.tr,
                      ),
                    ],
                  ),
                ),
                // Dashboard Content
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Stats Grid
                        Row(
                          children: [
                            Expanded(
                              child: Obx(() => _buildStatCard(
                                title: 'total_organizations'.tr,
                                value: '${statsController.organizationCount}',
                                icon: Icons.business_rounded,
                                color: AppColors.primaryColor,
                              )),
                            ),
                            const SizedBox(width: 24),
                            Expanded(
                              child: Obx(() => _buildStatCard(
                                title: 'active_projects'.tr,
                                value: '${statsController.projectCount}',
                                icon: Icons.construction_rounded,
                                color: AppColors.secondaryColor,
                              )),
                            ),
                            const SizedBox(width: 24),
                            Expanded(
                              child: Obx(() => _buildStatCard(
                                title: 'team_members'.tr,
                                value: '${statsController.userCount}',
                                icon: Icons.people_rounded,
                                color: AppColors.successColor,
                              )),
                            ),
                          ],
                        ),
                        const SizedBox(height: 24),
                        Row(
                          children: [
                            Expanded(
                              child: Obx(() => _buildStatCard(
                                title: 'price_subscription'.tr,
                                value: '${statsController.totalRevenue} TND',
                                icon: Icons.attach_money_rounded,
                                color: Colors.green,
                              )),
                            ),
                            const SizedBox(width: 24),
                            const Expanded(child: SizedBox()),
                            const SizedBox(width: 24),
                            const Expanded(child: SizedBox()),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMenuItem({
    required IconData icon,
    required String title,
    bool isSelected = false,
    required VoidCallback onTap,
  }) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        color: isSelected ? AppColors.primaryColor.withOpacity(0.1) : null,
      ),
      child: ListTile(
        leading: Icon(
          icon,
          color: isSelected ? AppColors.primaryColor : AppColors.textSecondary,
        ),
        title: Text(
          title,
          style: GoogleFonts.inter(
            color: isSelected ? AppColors.primaryColor : AppColors.textPrimary,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
          ),
        ),
        onTap: onTap,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
    );
  }

  Widget _buildUserProfile({
    required String name,
    required String email,
    required VoidCallback onLogout,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          CircleAvatar(
            radius: 24,
            backgroundColor: AppColors.primaryColor.withOpacity(0.1),
            child: Text(
              name.isNotEmpty ? name[0].toUpperCase() : '?',
              style: GoogleFonts.inter(
                color: AppColors.primaryColor,
                fontWeight: FontWeight.w600,
                fontSize: 20,
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            name,
            style: GoogleFonts.inter(
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            email,
            style: GoogleFonts.inter(
              fontSize: 12,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: onLogout,
            icon: const Icon(Icons.logout_rounded, size: 18),
            label: const Text('Logout'),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.textPrimary,
              side: BorderSide(color: AppColors.textSecondary),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: color),
          ),
          const SizedBox(height: 16),
          Text(
            value,
            style: GoogleFonts.inter(
              fontSize: 28,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            title,
            style: GoogleFonts.inter(
              color: AppColors.textSecondary,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRecentActivityList() {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          _buildActivityItem(
            icon: Icons.business_rounded,
            title: 'New organization added',
            description: 'Construction Corp. was added to organizations',
            time: '2 hours ago',
            color: AppColors.primaryColor,
          ),
          const Divider(height: 1),
          _buildActivityItem(
            icon: Icons.engineering_rounded,
            title: 'Project status updated',
            description: 'Bridge construction project is now in progress',
            time: '5 hours ago',
            color: AppColors.secondaryColor,
          ),
          const Divider(height: 1),
          _buildActivityItem(
            icon: Icons.people_rounded,
            title: 'New team member',
            description: 'John Doe joined the team',
            time: '1 day ago',
            color: AppColors.successColor,
          ),
        ],
      ),
    );
  }

  Widget _buildActivityItem({
    required IconData icon,
    required String title,
    required String description,
    required String time,
    required Color color,
  }) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: GoogleFonts.inter(
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  description,
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          Text(
            time,
            style: GoogleFonts.inter(
              fontSize: 12,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
