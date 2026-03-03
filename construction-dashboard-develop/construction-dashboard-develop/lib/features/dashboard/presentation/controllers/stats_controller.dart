import 'package:get/get.dart';
import 'package:dio/dio.dart';

class StatsController extends GetxController {
  final Dio _dio = Dio();
  final RxInt organizationCount = 0.obs;
  final RxInt userCount = 0.obs;
  final RxInt projectCount = 0.obs;
  final RxDouble totalRevenue = 0.0.obs;

  @override
  void onInit() {
    super.onInit();
    fetchStats();
  }

  Future<void> fetchStats() async {
    try {
      final response = await _dio.get('https://backend.piproject.io/api/organizations/stats/total');
      if (response.statusCode == 200) {
        final data = response.data['data'];
        organizationCount.value = data['organizationCount'] ?? 0;
        userCount.value = data['userCount'] ?? 0;
        projectCount.value = data['projectCount'] ?? 0;
        totalRevenue.value = data['totalRevenue'] ?? 0;
      }
    } catch (e) {
      print('Error fetching stats: $e');
    }
  }
}
