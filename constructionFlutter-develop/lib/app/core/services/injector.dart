// import 'package:constructionflutter/app/config/konnect_config.dart';
import 'package:constructionflutter/app/features/subscription/data/repositories/subscription_code_repo.dart';
import 'package:constructionflutter/app/core/helpers/dio_helper.dart';
import 'package:constructionflutter/app/core/helpers/hive_helper.dart';
import 'package:constructionflutter/app/core/services/network_service.dart';
import 'package:constructionflutter/app/features/konnetpayment/data/data_sources/konnect_payment_client.dart';
import 'package:constructionflutter/app/features/konnetpayment/data/data_sources/konnect_payment_client_impl.dart';
import 'package:constructionflutter/app/features/konnetpayment/data/repositories/konnect_payment_repository.dart';
import 'package:constructionflutter/app/features/konnetpayment/data/repositories/konnect_payment_repository_impl.dart';
import 'package:constructionflutter/app/features/login/data/data_sources/login_client_imp.dart';
import 'package:get_it/get_it.dart';
import '../../features/journal/data/repositories/journal_repo_impl.dart'; // impl JournalRepoImpl
import '../../features/journal/data/datasources/journal_client_impl.dart'; // JournalDataSourceImpl
import 'package:internet_connection_checker/internet_connection_checker.dart';
// import '../../features/journal/data/repositories/journal_repo.dart';
import '../../features/activity/data/data_sources/activity_client_impl.dart';
import '../../features/activity/data/repositories/activity_repo.dart';
import '../../features/centrePartage/data/data_sources/centrePartage_client_impl.dart';
import '../../features/centrePartage/data/repositories/reserve_repo.dart';
import '../../features/document/data/data_sources/document_client_impl.dart';
import '../../features/document/data/repositories/document_repo.dart';
import '../../features/eventReport/data/data_sources/event_report_client_impl.dart';
import '../../features/eventReport/data/repositories/event_report_repo.dart';
// import '../../features/journal/data/datasources/journal_client_impl.dart';
import '../../features/journal/data/repositories/journal_repo.dart';
import '../../features/events/data/data_sources/event_client_impl.dart';
import '../../features/events/data/repositories/event_repo.dart';
import '../../features/home/data/data_sources/home_client_impl.dart';
import '../../features/home/data/repositories/home_repo.dart';
import '../../features/login/data/repositories/login_repo.dart';
import '../../features/lots/data/data_sources/lot_client_impl.dart';
import '../../features/lots/data/repositories/lot_repo.dart';
import '../../features/notification/data/data_sources/notification_client_impl.dart';
import '../../features/notification/data/repositories/notification_repo.dart';
import '../../features/register/data/data_sources/register_client_imp.dart';
import '../../features/register/data/repositories/register_repo.dart';
import '../../features/reserves/data/data_sources/reserve_client_impl.dart';
import '../../features/reserves/data/repositories/reserve_repo.dart';
import '../../features/settings/data/data_sources/settings_client_imp.dart';
import '../../features/settings/data/repositories/settings_repo.dart';
import '../../features/subscription/data/data_sources/subscription_client_impl.dart';
import '../../features/subscription/data/datasources/subscription_code_datasource.dart';
// import '../../features/subscription/data/repositories/subscription_code_repo.dart';
import '../../features/subscription/data/repositories/subscription_repo.dart';
import '../../features/zone/data/data_sources/zone_client_impl.dart';
import '../../features/zone/data/repositories/zone_repo.dart';
import '../network/network_call.dart';
import '../network/network_info.dart';
import '../validators/validators.dart';

final injector = GetIt.instance;

Future<void> initSingletons() async {
  //services
  injector.registerLazySingleton<DioHelper>(() => DioHelper());

  injector.registerLazySingleton<NetworkCall>(
      () => NetworkCall(dioHelper: injector<DioHelper>()));

  injector.registerLazySingleton<HiveHelper>(() => HiveHelper());

  injector.registerLazySingleton<InternetConnectionChecker>(
      () => InternetConnectionChecker());

  injector.registerLazySingleton<NetworkInfo>(() =>
      NetworkInfoImp(connectionChecker: injector<InternetConnectionChecker>()));

  injector.registerLazySingleton<Validators>(() => Validators());

  // Network Service
  injector.registerLazySingleton<NetworkService>(() => NetworkService());

  //log in
  injector
      .registerLazySingleton<LoginDataSourceImpl>(() => LoginDataSourceImpl());
  injector.registerLazySingleton<LoginRepoImpl>(() => LoginRepoImpl(
      loginDataSource: injector<LoginDataSourceImpl>(),
      networkInfo: injector<NetworkInfo>()));

  //register
  injector.registerLazySingleton<RegisterDataSourceImpl>(
      () => RegisterDataSourceImpl());
  injector.registerLazySingleton<RegisterRepoImpl>(() => RegisterRepoImpl(
      registerDataSource: injector<RegisterDataSourceImpl>(),
      networkInfo: injector<NetworkInfo>()));

  //home
  injector
      .registerLazySingleton<HomeDataSourceImpl>(() => HomeDataSourceImpl());
  injector.registerLazySingleton<HomeRepoImpl>(() => HomeRepoImpl(
      homeDataSource: injector<HomeDataSourceImpl>(),
      networkInfo: injector<NetworkInfo>()));

  //lots
  injector.registerLazySingleton<LotDataSourceImpl>(() => LotDataSourceImpl());
  injector.registerLazySingleton<LotRepoImpl>(() => LotRepoImpl(
      lotDataSource: injector<LotDataSourceImpl>(),
      networkInfo: injector<NetworkInfo>()));

  //reserve
  injector.registerLazySingleton<ReserveDataSourceImpl>(
      () => ReserveDataSourceImpl());
  injector.registerLazySingleton<ReserveRepoImpl>(() => ReserveRepoImpl(
      reserveDataSource: injector<ReserveDataSourceImpl>(),
      networkInfo: injector<NetworkInfo>()));

  //event
  injector
      .registerLazySingleton<EventDataSourceImpl>(() => EventDataSourceImpl());
  injector.registerLazySingleton<EventRepoImpl>(() => EventRepoImpl(
      eventDataSource: injector<EventDataSourceImpl>(),
      networkInfo: injector<NetworkInfo>()));

  //subscription
  injector.registerLazySingleton<SubscriptionDataSourceImpl>(
      () => SubscriptionDataSourceImpl());
  injector.registerLazySingleton<SubscriptionRepoImpl>(() =>
      SubscriptionRepoImpl(
          subscriptionDataSource: injector<SubscriptionDataSourceImpl>(),
          networkInfo: injector<NetworkInfo>()));

  // subscription code
  injector.registerLazySingleton<SubscriptionCodeDataSource>(
      () => SubscriptionCodeDataSourceImpl());
  injector.registerLazySingleton<SubscriptionCodeRepo>(
      () => SubscriptionCodeRepoImpl(injector<SubscriptionCodeDataSource>()));

  //settings
  injector.registerLazySingleton<SettingsDataSourceImpl>(
      () => SettingsDataSourceImpl());
  injector.registerLazySingleton<SettingsRepoImpl>(() => SettingsRepoImpl(
      settingsDataSource: injector<SettingsDataSourceImpl>(),
      networkInfo: injector<NetworkInfo>()));

  //activity
  injector.registerLazySingleton<ActivityDataSourceImpl>(
      () => ActivityDataSourceImpl());
  injector.registerLazySingleton<ActivityRepoImpl>(() => ActivityRepoImpl(
      activityDataSource: injector<ActivityDataSourceImpl>(),
      networkInfo: injector<NetworkInfo>()));

  //notification
  injector.registerLazySingleton<NotificationDataSourceImpl>(
      () => NotificationDataSourceImpl());
  injector.registerLazySingleton<NotificationRepoImpl>(() =>
      NotificationRepoImpl(
          notificationDataSource: injector<NotificationDataSourceImpl>(),
          networkInfo: injector<NetworkInfo>()));

  //Document
  injector.registerLazySingleton<DocumentDataSourceImpl>(
      () => DocumentDataSourceImpl());
  injector.registerLazySingleton<DocumentRepoImpl>(() => DocumentRepoImpl(
      documentDataSource: injector<DocumentDataSourceImpl>(),
      networkInfo: injector<NetworkInfo>()));

  //Zone
  injector
      .registerLazySingleton<ZoneDataSourceImpl>(() => ZoneDataSourceImpl());
  injector.registerLazySingleton<ZoneRepoImpl>(() => ZoneRepoImpl(
      zoneDataSource: injector<ZoneDataSourceImpl>(),
      networkInfo: injector<NetworkInfo>()));

  //Konnect Payment
  injector.registerLazySingleton<KonnectPaymentClient>(
      () => KonnectPaymentClientImpl(networkCall: injector<NetworkCall>()));
  injector.registerLazySingleton<KonnectPaymentRepository>(() =>
      KonnectPaymentRepositoryImpl(
          konnectPaymentClient: injector<KonnectPaymentClient>()));

  // Event Report
  injector.registerLazySingleton<EventRapportDataSourceImpl>(
      () => EventRapportDataSourceImpl());
  injector.registerLazySingleton<EventRapportRepoImpl>(() =>
      EventRapportRepoImpl(
          eventRapportDataSource: injector<EventRapportDataSourceImpl>(),
          networkInfo: injector<NetworkInfo>()));

injector.registerLazySingleton<JournalDataSourceImpl>(() => JournalDataSourceImpl());

injector.registerLazySingleton<JournalRepository>(() => JournalRepoImpl(
  networkInfo: injector<NetworkInfo>(),
  journalDataSource: injector<JournalDataSourceImpl>(),
));

  injector.registerLazySingleton<CentrePartageDataSourceImpl>(
      () => CentrePartageDataSourceImpl());
  injector.registerLazySingleton<CentrePartageRepoImpl>(() =>
      CentrePartageRepoImpl(
          centrePartageDataSource: injector<CentrePartageDataSourceImpl>(),
          networkInfo: injector<NetworkInfo>()));
}
