import 'package:get/instance_manager.dart';

import '../../../../../core/services/injector.dart';
import '../../../../konnetpayment/data/repositories/konnect_payment_repository.dart';
import '../../../../konnetpayment/presentation/manager/konnect_payment_controller.dart';
import '../../../../subscription/presentation/manager/controllers/subscription_controller.dart';
import '../controllers/role_controller.dart';
import '../controllers/user_controller.dart';

class UserBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(
      () => UserController(),
    );
    Get.lazyPut(
      () => RoleController(),
    );
    Get.lazyPut(
      () => SubscriptionController(),
    );
    Get.lazyPut(
      () => KonnectPaymentController(
        repository: injector<KonnectPaymentRepository>(),
      ),
    );
  }
}
