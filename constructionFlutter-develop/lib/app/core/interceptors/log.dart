import 'package:dio/dio.dart';

import '../log/log.dart';

///Log interceptor settings
class LoggingInterceptor extends Interceptor {
  DateTime? startTime;
  DateTime? endTime;

  @override
  onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    startTime = DateTime.now();
    Log.d("----------Request Start---------");
    Log.i(" path :${options.path}");

    // if(options.path.contains(Api.getCountriesListApiCall)){
    //   options.baseUrl=Api.nartaqiBaseUrl;
    // }

    ///print full path request
    if (options.queryParameters.isEmpty) {
      if (options.path.startsWith('http://') || options.path.startsWith('https://')) {
        // Path is already a full URL
        Log.i("RequestUrl:${options.path}");
      } else {
        // Path is relative, prepend baseUrl
        Log.i("RequestUrl:${options.baseUrl}${options.path}");
      }
    } else {
      ///If queryParameters is not empty, splice into a complete URL
      if (options.path.startsWith('http://') || options.path.startsWith('https://')) {
        // Path is already a full URL with query parameters
        Log.i("RequestUrl:${options.path}?${Transformer.urlEncodeMap(options.queryParameters)}");
      } else {
        // Path is relative with query parameters
        Log.i("RequestUrl:${options.baseUrl}${options.path}?${Transformer.urlEncodeMap(options.queryParameters)}");
      }
    }

    Log.w("RequestMethod:${options.method}");
    Log.w("RequestHeaders:${options.headers}");
    Log.w("RequestContentType:${options.contentType}");
    Log.w(
        "RequestDataOptions:${options.data is FormData ? (options.data as FormData).fields.toString() : options.data.toString()}");

    return super.onRequest(options, handler);
  }

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    endTime = DateTime.now();
    //Request duration
    int duration = endTime!.difference(startTime!).inMilliseconds;
    Log.i("----------End Request $duration millisecond---------");
    super.onResponse(response, handler);
  }

  @override
  void onError(DioError err, ErrorInterceptorHandler handler) {
    Log.e("--------------Error-----------");
    Log.e(err.message.toString());
    super.onError(err, handler);
  }
}
