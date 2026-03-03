import 'dart:convert';
import 'dart:io';

import 'package:constructionflutter/app/core/core.dart';
import 'package:dio/dio.dart';
import 'package:get/get.dart' as getx;

import '../helpers/helpers.dart';

class NetworkCall {
  DioHelper dioHelper;

  NetworkCall({required this.dioHelper});

  Future<Response> _request<T>(
    String url, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    CancelToken? cancelToken,
    required Options options,
    Map<String, dynamic>? headers,
    void Function(int, int)? onSendProgress,
  }) async {
    // ✅ Do NOT overwrite global dio headers.
    // Merge global headers + per-request headers into options.headers.
    final mergedHeaders = <String, dynamic>{};
    mergedHeaders.addAll(dioHelper.dio.options.headers);
    if (headers != null) mergedHeaders.addAll(headers);

    options.headers = mergedHeaders;

    return await dioHelper.dio.request(
      url,
      onSendProgress: onSendProgress,
      data: data,
      queryParameters: queryParameters,
      options: options,
      cancelToken: cancelToken,
    );
  }

  Future<Map<String, dynamic>> request(
    String url, {
    dynamic params,
    Map<String, dynamic>? queryParameters,
    CancelToken? cancelToken,
    required Options options,
  }) async =>
      await _handleException(_request(
        url,
        data: params,
        queryParameters: queryParameters,
        options: options,
        cancelToken: cancelToken,
      ));

  Stream<Map<String, dynamic>> requestStream<Response>(
    Method method,
    String url, {
    required Options options,
    Function(int code, String msg)? onError,
    Map<String, dynamic>? params,
    Map<String, dynamic>? queryParameters,
    CancelToken? cancelToken,
    Map<String, dynamic>? headers,
  }) =>
      Stream.fromFuture(_handleException(
        _request(
          url,
          data: params,
          queryParameters: queryParameters,
          options: options,
          cancelToken: cancelToken,
          headers: headers,
        ),
      ));

  Future<Map<String, dynamic>> _handleException(
      Future<Response<dynamic>> function) async {
    try {
      final response = await function;

      final dynamic body = response.data;
      late final Map<String, dynamic> result;

      // ✅ Stable parsing
      if (body is Map<String, dynamic>) {
        result = body;
      } else if (body is List) {
        result = {'data': body};
      } else if (body is String) {
        if (body.trim().isEmpty) {
          result = {'data': null};
        } else {
          final decoded = jsonDecode(body);
          if (decoded is Map<String, dynamic>) {
            result = decoded;
          } else if (decoded is List) {
            result = {'data': decoded};
          } else {
            result = {'data': decoded};
          }
        }
      } else {
        result = {'data': body};
      }

      Log.i(response.realUri.toString());
      Log.i(result.toString());

      if (response.statusCode == ErrorStatus.success ||
          response.statusCode == ErrorStatus.created) {
        return result;
      }

      if (result['error'] == 'invalid_token') {
        throw ServerException(
          message: result['error_description'] ?? 'Invalid token',
        );
      }

      if (result['statusCode'] == ErrorStatus.badRequest ||
          response.statusCode == ErrorStatus.badRequest) {
        throw BadRequestException(message: result['message']);
      }

      if (response.statusCode == ErrorStatus.unAuthorized) {
        await injector<HiveHelper>().logout();
        await getx.Get.offAllNamed(AppRoutes.LOGIN);
        Helper.showNotification('Session Expiré');

        throw UnAuthorizedException(message: result['message']);
      } else if (response.statusCode == ErrorStatus.forbidden) {
        throw UnVerifiedException();
      } else {
        late final String errorMessage;
        if (result['message'] is List) {
          errorMessage = (result['message'] as List).first.toString();
        } else {
          errorMessage = result['message']?.toString() ?? 'Unknown error';
        }
        throw ServerException(message: errorMessage);
      }
    } on DioError catch (dioError) {
      if (dioError.error is SocketException) {
        throw const SocketException('no connect');
      }

      final response = dioError.response;
      if (response == null) {
        throw ServerException(message: dioError.message ?? 'Network error');
      }

      final dynamic responseBody = response.data;

      Log.e(response.requestOptions.uri.toString());
      Log.i(response.toString());

      if (response.statusCode == ErrorStatus.unAuthorized) {
        throw UnAuthorizedException(message: responseBody.toString());
      } else if (response.statusCode == ErrorStatus.forbidden) {
        throw UnVerifiedException();
      } else {
        late final String errorMessage;
        if (responseBody is Map && responseBody['message'] is List) {
          errorMessage = responseBody['message'].first.toString();
        } else if (responseBody is Map && responseBody['message'] != null) {
          errorMessage = responseBody['message'].toString();
        } else {
          errorMessage = responseBody?.toString() ?? 'Server error';
        }
        throw ServerException(message: errorMessage);
      }
    } catch (error) {
      rethrow;
    }
  }
}
