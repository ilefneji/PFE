import 'package:get/get.dart';
import '../../../../core/services/injector.dart';
import '../../data/repositories/konnect_payment_repository.dart';
import 'konnect_payment_controller.dart';

class KonnectPaymentBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<KonnectPaymentController>(
      () => KonnectPaymentController(
        repository: injector<KonnectPaymentRepository>(),
      ),
    );
  }
}
