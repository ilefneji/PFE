import 'package:dio/dio.dart';

import '../helpers/hive_helper.dart';
import '../services/injector.dart';




///Header management interceptor
class AuthInterceptor extends Interceptor {
  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    // TODO: add header to each request {
    //  options.headers["Authorization"] = " $value"
    //  }

    options.headers["Accept"] = "application/json";
final token = injector<HiveHelper>().getToken();
if (token != null && token.trim().isNotEmpty) {
  options.headers['Authorization'] = 'Bearer $token';
}
    super.onRequest(options, handler);
  }
}
