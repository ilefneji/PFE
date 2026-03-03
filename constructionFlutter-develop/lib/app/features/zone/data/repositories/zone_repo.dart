import 'package:dartz/dartz.dart';

import '../../../../core/helpers/failure_helper.dart';
import '../../../../core/network/failures.dart';
import '../../../../core/network/network_info.dart';
import '../data_sources/zone_client_impl.dart';
import '../models/zone_model.dart';
import 'zone.dart';

class ZoneRepoImpl implements  ZoneRepository {
  NetworkInfo networkInfo;
  ZoneDataSourceImpl zoneDataSource;

  ZoneRepoImpl({
    required this.networkInfo,
    required this.zoneDataSource,
  });



  @override
  Future<Either<Failure, Map<String, dynamic>>> addZone(ZoneModel ZoneModel) => FailureHelper.instance(
        method: () async => await zoneDataSource.addZone(ZoneModel),
        networkInfo: networkInfo,
      );


  @override
  Future<Either<Failure, List<ZoneModel>?>> getAllZoneByProjectId(int idProject) => FailureHelper.instance(
    method: () async => await zoneDataSource.getAllZoneByProjectId(idProject),
    networkInfo: networkInfo,
  );

  @override
  Future<Either<Failure, Map<String, dynamic>>> deleteZone(int id) => FailureHelper.instance(
    method: () async => await zoneDataSource.deleteZone(id),
    networkInfo: networkInfo,
  );
}
