import 'package:get/get.dart';

import '../../../../../core/core.dart';

class DetailsController extends GetxController with StateMixin<DetailsController> {

  Future<void> logout() async {
    await injector<HiveHelper>().logout();
    await Get.toNamed(AppRoutes.LOGIN);
  }
}
