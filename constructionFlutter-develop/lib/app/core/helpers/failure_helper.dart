import 'dart:io';

import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';

import '../network/exceptions.dart';
import '../network/failures.dart';
import '../network/network_info.dart';

class FailureHelper {
  static FailureHelper? _instance;

  FailureHelper._();

  static FailureHelper get instance {
    _instance ??= FailureHelper._();
    return _instance!;
  }

  Future<Either<Failure, T>> call<T>(
      {Future<T> Function()? method,
      NetworkInfo? networkInfo,
      Future<T> Function()? methodLocal}) async {
    assert(method != null || methodLocal != null,
        "There is an error you don't call method or methodLocal");

    if (networkInfo == null || await networkInfo.isConnected) {
      try {
        if (method != null) {
          return Right(await method());
        } else {
          if (methodLocal != null) {
            return call(method: methodLocal);
          } else {
            return const Left(ConnectionFailure());
          }
        }
      } on ServerException catch (error) {
        return Left(ServerFailure(message: error.message));
      } on UnAuthorizedException catch(error) {
        return Left(UnAuthorizedFailure(message: error.message));
      } on BadRequestException catch(error) {
        return Left(BadRequestFailure(message: error.message));
      } on DatabaseException {
        return const Left(DatabaseFailure());
      } on SocketException {
        return const Left(ConnectionFailure());
      } catch (error) {
        return Left(ExceptionFailure(message: error.toString()));
      }
    } else {
      if (methodLocal != null) {
        return call(method: methodLocal);
      } else {
        return const Left(ConnectionFailure());
      }
    }
  }

  Future<void> handleFailures(Failure failure, BuildContext context) async {
    await AwesomeDialog(
      context: context,
      dialogType: DialogType.error,
      animType: AnimType.rightSlide,
      headerAnimationLoop: false,
      title: 'Sorry',
      desc: failure.message,
      btnOkColor: Colors.red,
    ).show();
    switch (failure.runtimeType) {
      case ExceptionFailure _:
        break;
      case ConnectionFailure _:
        break;
      case UnAuthorizedFailure _:
        //HiveHelper().logout(context);
        break;
      case BadRequestFailure _:
        break;
      case UnVerifiedFailure _:
        break;
      case DatabaseFailure _:
        break;
      default:
        break;
    }
  }
}
