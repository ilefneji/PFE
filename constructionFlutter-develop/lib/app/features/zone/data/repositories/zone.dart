import 'package:dartz/dartz.dart';

import '../../../../core/network/failures.dart';
import '../models/zone_model.dart';


abstract class ZoneRepository {

  Future<Either<Failure, Map<String, dynamic>>> addZone(ZoneModel zoneModel);
  Future<Either<Failure, List<ZoneModel>?>> getAllZoneByProjectId(int idProject);
  Future<Either<Failure, Map<String, dynamic>>> deleteZone(int id);

}
