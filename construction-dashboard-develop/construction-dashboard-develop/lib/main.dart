import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'features/auth/data/repositories/auth_repository_impl.dart';
import 'features/auth/domain/repositories/auth_repository.dart';
import 'features/auth/presentation/controllers/auth_controller.dart';
import 'features/auth/presentation/pages/login_page.dart';
import 'features/dashboard/presentation/pages/dashboard_page.dart';
import 'core/theme/app_theme.dart';
import 'core/translations/app_translations.dart';
import 'features/organization/presentation/pages/organization_list_page.dart';
import 'features/organization/presentation/pages/add_organization_page.dart';
import 'features/organization/presentation/binding/organization_bindinig.dart';
import 'features/config/presentation/pages/config_page.dart';
import 'features/config/presentation/pages/subscription_list_page.dart';
import 'features/config/presentation/binding/config_binding.dart';
import 'features/task/presentation/screens/task_list_screen.dart';
import 'features/task/presentation/screens/task_control_list_screen.dart';
import 'features/task/presentation/bindings/task_binding.dart';
import 'features/users/presentation/binding/user_binding.dart';
import 'features/users/presentation/pages/user_list_page.dart';
import 'features/users/presentation/pages/user_detail_page.dart';
import 'features/project/presentation/binding/project_binding.dart';
import 'features/project/presentation/screens/project_list_screen.dart';
import 'features/lot/presentation/screens/lot_list_screen.dart';
import 'features/lot/presentation/bindings/lot_binding.dart';
import 'features/search/presentation/binding/search_binding.dart';
import 'features/search/presentation/pages/search_results_page.dart';
import 'features/search/presentation/controllers/search_controller.dart';
import 'core/network/api_client.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  void _initDependencies() {
    // Core dependencies
    Get.put(ApiClient());

    // Auth dependencies
    final authRepository = AuthRepositoryImpl(
      storage: const FlutterSecureStorage(),
    );
    Get.put<AuthRepository>(authRepository);
    Get.put(AuthController(authRepository));
    
    // Initialize bindings
    ConfigBinding().dependencies();
    TaskBinding().dependencies();
    UserBinding().dependencies();
    ProjectBinding().dependencies();
    LotBinding().dependencies();
    SearchBinding().dependencies();
    
    // Initialize global search controller
    Get.put(GlobalSearchController());
  }

  @override
  Widget build(BuildContext context) {
    _initDependencies();

    return GetMaterialApp(
      title: 'Construction Dashboard',
      theme: AppTheme.lightTheme,
      translations: AppTranslations(),
      locale: const Locale('fr', 'FR'),
      fallbackLocale: const Locale('fr', 'FR'),
      initialRoute: '/login',
      debugShowCheckedModeBanner: false,
      getPages: [
        GetPage(
          name: '/login',
          page: () => LoginPage(),
        ),
        GetPage(
          name: '/dashboard',
          page: () => const DashboardPage(),
          binding: OrganizationBinding(),
        ),
        GetPage(
          name: '/organizations',
          page: () => const OrganizationListPage(),
          binding: OrganizationBinding(),
        ),
        GetPage(
          name: '/organizations/add',
          page: () => AddOrganizationPage(),
          binding: OrganizationBinding(),
        ),
        GetPage(
          name: '/config',
          page: () => const ConfigPage(),
          binding: ConfigBinding(),
        ),
        GetPage(
          name: '/config/subscriptions',
          page: () => const SubscriptionListPage(),
          binding: ConfigBinding(),
        ),
        GetPage(
          name: '/tasks',
          page: () => const TaskListScreen(),
          binding: BindingsBuilder(() => TaskBinding().dependencies()),
        ),
        GetPage(
          name: '/task-controls',
          page: () => const TaskControlListScreen(),
          binding: BindingsBuilder(() => TaskBinding().dependencies()),
        ),
        // Users feature routes
        GetPage(
          name: '/users',
          page: () => const UserListPage(),
          binding: BindingsBuilder(() => UserBinding().dependencies()),
        ),

        GetPage(
          name: '/users/:id',
          page: () => const UserDetailPage(),
          binding: BindingsBuilder(() => UserBinding().dependencies()),
        ),

        // Project feature routes
        GetPage(
          name: '/projects',
          page: () => const ProjectListScreen(),
          binding: BindingsBuilder(() => ProjectBinding().dependencies()),
        ),

        // Lot feature routes
        GetPage(
          name: '/lots',
          page: () => const LotListScreen(),
          binding: BindingsBuilder(() => LotBinding().dependencies()),
        ),

        // Search feature route
        GetPage(
          name: '/search',
          page: () => SearchResultsPage(searchController: Get.find<GlobalSearchController>()),
          binding: BindingsBuilder(() => SearchBinding().dependencies()),
        ),

      ],
    );
  }
}
