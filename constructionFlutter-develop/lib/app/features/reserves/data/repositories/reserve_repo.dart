import 'package:dartz/dartz.dart';

import '../../../../core/helpers/failure_helper.dart';
import '../../../../core/network/failures.dart';
import '../../../../core/network/network_info.dart';
import '../../domain/models/task_reserve_model.dart';
import '../data_sources/reserve_client_impl.dart';
import '../models/reserve_model.dart';
import 'reserve.dart';

class ReserveRepoImpl implements  ReserveRepository {
  NetworkInfo networkInfo;
  ReserveDataSourceImpl reserveDataSource;

  ReserveRepoImpl({
    required this.networkInfo,
    required this.reserveDataSource,
  });



  @override
  Future<Either<Failure, Map<String, dynamic>>> addReserve(ReserveModel projectModel) => FailureHelper.instance(
        method: () async => await reserveDataSource.addReserve(projectModel),
        networkInfo: networkInfo,
      );
  @override
  Future<Either<Failure, List<ReserveModel>?>> getAllReservesById(int idProject) => FailureHelper.instance(
    method: () async => await reserveDataSource.getAllReservesById(idProject),
    networkInfo: networkInfo,
  );
  
  @override
  Future<Either<Failure, List<TaskReserveModel>?>> getTasks() => FailureHelper.instance(
    method: () async => await reserveDataSource.getTasks(),
    networkInfo: networkInfo,
  );

}
