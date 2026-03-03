import 'package:get/get.dart';

import '../../features/activity/presentation/pages/activity_screen_detail.dart';
import '../../features/activity/presentation/pages/add_activity/add_activity_screen.dart';
import '../../features/calendar/calendar.dart';
import '../../features/centrePartage/presentation/manager/bindings/centrePartage_binding.dart';
import '../../features/centrePartage/presentation/pages/centrePartage_screen.dart';
import '../../features/centrePartage/presentation/pages/gallery_screen.dart';
import '../../features/details/details.dart';
import '../../features/document/presentation/manager/bindings/file_binding.dart';
import '../../features/document/presentation/manager/bindings/folder_binding.dart';
import '../../features/document/presentation/pages/file/add_file_screen.dart';
import '../../features/document/presentation/pages/file/file_screen.dart';
import '../../features/document/presentation/pages/folder/add_folder_screen.dart';
import '../../features/document/presentation/pages/folder/folder_screen.dart';
import '../../features/eventReport/presentation/manager/bindings/event_report_binding.dart';
import '../../features/eventReport/presentation/pages/event_report_screen.dart';
import '../../features/journal/presentation/manager/bindings/journal_binding.dart';
import '../../features/journal/presentation/pages/journals_screen.dart';
import '../../features/journal/presentation/pages/journal_detail_screen.dart';
import '../../features/journal/presentation/pages/journal_form_screen.dart';
import '../../features/events/presentation/manager/bindings/event_binding.dart';
import '../../features/events/presentation/pages/add_event/add_event_screen.dart';
import '../../features/events/presentation/pages/contol_rapport/add_control_rapport_screen.dart';
import '../../features/events/presentation/pages/contol_rapport/details_control_rapport_screen.dart';
import '../../features/events/presentation/pages/event_activity_details_screen.dart';
import '../../features/events/presentation/pages/event_details_screen.dart';
import '../../features/events/presentation/pages/process_verbal/add_process_verbal_screen.dart';
import '../../features/events/presentation/pages/process_verbal/details_pv_screen.dart';
import '../../features/home/home.dart';
import '../../features/home/presentation/manager/bindings/projet_binding.dart';
import '../../features/home/presentation/pages/add-user/list_user_screen.dart';
import '../../features/home/presentation/pages/project/project_screen.dart';
import '../../features/login/login.dart';
import '../../features/login/presentation/pages/forget_password_screen.dart';
import '../../features/login/presentation/manager/bindings/login_binding.dart';
import '../../features/login/presentation/manager/bindings/complete_profile_binding.dart';
import '../../features/login/presentation/pages/complete_profile_screen.dart';

import '../../features/lots/presentation/manager/bindings/lot_binding.dart';
import '../../features/lots/presentation/pages/add_lot/add_lot_screen.dart';
import '../../features/lots/presentation/pages/add_user_lot_screen.dart';
import '../../features/lots/presentation/pages/list_user_lot_screen.dart';
import '../../features/lots/presentation/pages/lot_details_screen.dart';
import '../../features/notification/notification.dart';
import '../../features/register/register.dart';
import '../../features/reserves/presentation/manager/bindings/reserve_binding.dart';
import '../../features/reserves/presentation/pages/add_reserve/add_reserve_screen.dart';
import '../../features/reserves/presentation/pages/detail_reserve_screen.dart';
import '../../features/settings/presentation/manager/bindings/change_password_binding.dart';
import '../../features/settings/presentation/manager/bindings/settings_binding.dart';
import '../../features/settings/presentation/pages/menu_screen.dart';
import '../../features/settings/presentation/pages/settings_screen.dart';
import '../../features/home/presentation/widgets/stakeholders_screen.dart';
import '../../features/subscription/presentation/manager/bindings/subscription_binding.dart';
import '../../features/subscription/presentation/pages/paiment_screen.dart';
import '../../features/subscription/presentation/pages/subscription_screen.dart';
import '../../features/zone/presentation/manager/bindings/zone_binding.dart';
import '../../features/zone/presentation/pages/add_zone/add_zone_screen.dart';
import '../../features/zone/presentation/pages/zone_screen.dart';
import '../../features/konnetpayment/presentation/manager/konnect_payment_binding.dart';
import '../../features/konnetpayment/presentation/pages/konnect_payment_form.dart';
import '../../features/konnetpayment/presentation/pages/konnect_payment_webview.dart';
import '../helpers/hive_helper.dart';
import '../services/injector.dart';
import 'app_routes.dart';

class AppPages {
  static String getInitialRoute() {
    final hiveHelper = injector<HiveHelper>();
    final token = hiveHelper.getToken();
    final user = hiveHelper.getUser();
    print("${user?.firstname} ${user?.lastname} - ${user?.email} - ${user?.isActive}");
    if (token == null) {
      return AppRoutes.FIRST;
    }
    
    // If user exists but is not active, redirect to complete profile
    if (user != null && (user.isActive ?? false) == false) {
      return AppRoutes.COMPLETE_PROFILE;
    }
    
    // Otherwise, go to home
    return AppRoutes.HOME;
  }
  
  static final INITIAL = getInitialRoute();

  static final routes = [
    ///Main Screen
    GetPage(name: AppRoutes.FIRST, page: () => const FistScreen()),
    GetPage(
        name: AppRoutes.LOGIN,
        page: () => const LoginScreen(),
        binding: LoginBinding()),
    GetPage(
        name: AppRoutes.REGISTER,
        page: () => const RegisterScreen(),
        binding: RegisterBinding()),
    GetPage(
        name: AppRoutes.HOME,
        page: () => HomeMainScreen(),
        binding: HomeBinding()),
    GetPage(
        name: AppRoutes.COMPLETE_PROFILE,
        page: () => CompleteProfileScreen(),
        binding: CompleteProfileBinding()),
    GetPage(
      name: AppRoutes.FORGOT_PASSWORD,
      page: () => const ForgetPasswordScreen(),
    ),
    GetPage(
        name: AppRoutes.CALENDAR,
        page: () => const CalendarScreen(),
        binding: CalendarBinding()),
    GetPage(
        name: AppRoutes.DETAILS,
        page: () => const DetailsScreen(),
        binding: DetailsBinding()),
    GetPage(
        name: AppRoutes.NOTIFICATION,
        page: () => NotificationScreen(),
        binding: NotificationBinding()),
    GetPage(
        name: AppRoutes.SETTINGS,
        page: () => const SettingsScreen(),
        binding: SettingsBinding()),
    GetPage(
        name: AppRoutes.MENU_SELECT,
        page: () => const MenuScreen(),
        binding: ChangePasswordBinding()),

    /// PROJECT
    GetPage(name: AppRoutes.ADD_PROJECT, page: () => AddProjectScreen()),
    GetPage(
        name: AppRoutes.ADD_PLANNING, page: () => const AddPlanningScreen()),
    GetPage(
        name: AppRoutes.PROJECT,
        page: () => const ProjectScreen(),
        binding: ProjectBinding()),

    /// Users
    GetPage(
        name: AppRoutes.ADD_USER,
        page: () => const AddUserScreen(),
        binding: UserBinding()),
    GetPage(
        name: AppRoutes.LIST_USER,
        page: () => const ListUsersScreen(),
        binding: UserBinding()),

    /// Lots
    GetPage(
        name: AppRoutes.ADD_LOT,
        page: () => AddLotScreen(),
        binding: LotBinding()),
    GetPage(
        name: AppRoutes.LOT,
        page: () => const LotDetailScreen(),
        binding: LotBinding()),
    GetPage(
        name: AppRoutes.LIST_USER_LOT,
        page: () => const ListUsersLotScreen(),
        binding: UserBinding()),
    GetPage(
        name: AppRoutes.ADD_USER_LOT,
        page: () => const AddUserLotScreen(),
        binding: UserBinding()),

    /// Events
    GetPage(
        name: AppRoutes.ADD_EVENT,
        page: () => AddEventScreen(),
        binding: EventBinding()),
    GetPage(
        name: AppRoutes.EVENT,
        page: () => const EventDetailScreen(),
        binding: EventBinding()),
    GetPage(
        name: AppRoutes.PROCESS_VERBAL_DETAIL,
        page: () => const EventActivityDetailScreen()),

    /// Reserves
    GetPage(
        name: AppRoutes.ADD_RESERVE,
        page: () => AddReserveScreen(),
        binding: ReserveBinding()),
    GetPage(
      name: AppRoutes.RESERVE_DETAIL,
      page: () => ReserveDetailScreen(),
    ),

    /// Subs
    GetPage(
        name: AppRoutes.SUBSCRIPTION,
        page: () => const SubscriptionScreen(),
        binding: SubscriptionBinding()),
    GetPage(
        name: AppRoutes.PAIMENT,
        page: () => const PaimentScreen(),
        binding: SubscriptionBinding()),

    /// PV
    GetPage(
      name: AppRoutes.ADD_RE,
      page: () => AddEventRapportScreen(),
    ),
    GetPage(
      name: AppRoutes.ADD_PV,
      page: () => AddProcessVerbalScreen(),
    ),
    GetPage(
      name: AppRoutes.DETAILS_RE,
      page: () => DetailEventRapportScreen(),
    ),
    GetPage(
      name: AppRoutes.DETAILS_PV,
      page: () => DetailPvScreen(),
    ),

    /// Activity
    GetPage(
      name: AppRoutes.ADD_ACTIVITY,
      page: () => AddActivityScreen(),
    ),
    GetPage(
      name: AppRoutes.DETAILS_RE,
      page: () => DetailEventRapportScreen(),
    ),
    GetPage(
      name: AppRoutes.ACTIVITY_DETAIL,
      page: () => ActivityDetailScreen(),
    ),

    /// zone
    GetPage(
      name: AppRoutes.ADD_ZONE,
      page: () => AddZoneScreen(),
    ),
    GetPage(
        name: AppRoutes.ZONE,
        page: () => const ZoneScreen(),
        binding: ZoneBinding()),

    /// zone
    GetPage(name: AppRoutes.ADD_FOLDER, page: () => AddFolderScreen()),
    GetPage(
        name: AppRoutes.ADD_FILE,
        page: () => AddFileScreen(),
        binding: ZoneBinding()),
    GetPage(
        name: AppRoutes.FOLDERS,
        page: () => const FolderScreen(),
        binding: FolderBinding()),
    GetPage(
        name: AppRoutes.FILES,
        page: () => const FileScreen(),
        binding: FileBinding()),

    GetPage(
      name: AppRoutes.STAKEHOLDERS,
      page: () => const StakeholdersScreen(),
      binding: HomeBinding(),
    ),

    /// Konnect Payment
    GetPage(
      name: AppRoutes.KONNECT_PAYMENT,
      page: () => KonnectPaymentForm(
        amount: Get.arguments['amount'] ?? 0.0,
        orderId: Get.arguments['orderId'] ?? '',
        onPaymentComplete: Get.arguments['onPaymentComplete'],
      ),
      binding: KonnectPaymentBinding(),
    ),
    GetPage(
      name: AppRoutes.EVENT_REPORT,
      page: () => const EventRapportScreen(),
      binding:  EventRapportBinding(),
    ),

    /// Journal de Chantier
    GetPage(
      name: AppRoutes.JOURNALS,
      page: () => const JournalsScreen(isStandalone: true),
      binding: JournalBinding(),
    ),
    GetPage(
      name: AppRoutes.JOURNAL_DETAIL,
      page: () => const JournalDetailScreen(),
      binding: JournalBinding(),
    ),
    GetPage(
      name: AppRoutes.JOURNAL_FORM,
      page: () => const JournalFormScreen(),
      binding: JournalBinding(),
    ),
    GetPage(
      name: AppRoutes.GALLERY,
      page: () =>  GalleryScreen(),
      binding: CentrePartageBinding(),
    ),
    GetPage(
      name: AppRoutes.CENTRE_PARTAGE,
      page: () =>  CentrePartageScreen(),
      binding: CentrePartageBinding(),
    ),


  ];
}
