import 'package:dartz/dartz.dart';

import '../../../../core/helpers/failure_helper.dart';
import '../../../../core/network/failures.dart';
import '../../../../core/network/network_info.dart';
import '../data_sources/lot_client_impl.dart';
import '../models/lot_model.dart';
import 'lot.dart';

class LotRepoImpl implements  LotRepository {
  NetworkInfo networkInfo;
  LotDataSourceImpl lotDataSource;

  LotRepoImpl({
    required this.networkInfo,
    required this.lotDataSource,
  });



  @override
  Future<Either<Failure, Map<String, dynamic>>> addLot(LotModel lotModel) => FailureHelper.instance(
        method: () async => await lotDataSource.addLot(lotModel),
        networkInfo: networkInfo,
      );
  @override
  Future<Either<Failure, Map<String, dynamic>>> updateLot(LotModel lotModel) => FailureHelper.instance(
    method: () async => await lotDataSource.updateLot(lotModel),
    networkInfo: networkInfo,
  );
  @override
  Future<Either<Failure, List<LotModel>?>> getAllLotsById(int idLot) => FailureHelper.instance(
    method: () async => await lotDataSource.getAllLotsById(idLot),
    networkInfo: networkInfo,
  );

}
