import 'package:get/instance_manager.dart';

import '../../../../../core/services/injector.dart';
import '../../../../konnetpayment/data/repositories/konnect_payment_repository.dart';
import '../../../../konnetpayment/presentation/manager/konnect_payment_controller.dart';
import '../controllers/subscription_controller.dart';

class SubscriptionBinding extends Bindings {
  @override
  void dependencies() {
    Get.put(
      SubscriptionController(),
    );
    Get.lazyPut<KonnectPaymentController>(
          () => KonnectPaymentController(
        repository: injector<KonnectPaymentRepository>(),
      ),
    );  }
}
