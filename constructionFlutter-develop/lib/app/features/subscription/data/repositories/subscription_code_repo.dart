import 'package:dartz/dartz.dart';

import '../../../../core/network/failures.dart';
import '../datasources/subscription_code_datasource.dart';

abstract class SubscriptionCodeRepo {
  Future<Either<Failure, Map<String, dynamic>>> verifySubscriptionCode(String code);
  Future<Either<Failure, Map<String, dynamic>>> useSubscriptionCode(String code);
}

class SubscriptionCodeRepoImpl implements SubscriptionCodeRepo {
  final SubscriptionCodeDataSource _dataSource;

  SubscriptionCodeRepoImpl(this._dataSource);

  @override
  Future<Either<Failure, Map<String, dynamic>>> verifySubscriptionCode(String code) async {
    return await _dataSource.verifySubscriptionCode(code);
  }

  @override
  Future<Either<Failure, Map<String, dynamic>>> useSubscriptionCode(String code) async {
    return await _dataSource.useSubscriptionCode(code);
  }
}
