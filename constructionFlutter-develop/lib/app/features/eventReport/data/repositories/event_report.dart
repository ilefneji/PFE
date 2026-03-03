import 'package:dartz/dartz.dart';

import '../../../../core/network/failures.dart';
import '../../../events/data/models/control_rapport_model.dart';
import '../../../events/data/models/pv_model.dart';


abstract class EventRapportRepository {

  Future<Either<Failure, List<EventRapportModel>?>> getAllRapportByProjectId(int idProject);
  Future<Either<Failure, List<PvModel>?>> getAllPvCommentByProjectId(int idProject);


}
