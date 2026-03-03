import 'package:dartz/dartz.dart';

import '../../../../core/network/failures.dart';
import '../../domain/models/task_reserve_model.dart';
import '../models/reserve_model.dart';
import 'package:constructionflutter/app/features/activity/data/models/activity.dart';


abstract class ReserveRepository {

  Future<Either<Failure, Map<String, dynamic>>> addReserve(ReserveModel projectModel);
  Future<Either<Failure, List<ReserveModel>?>> getAllReservesById(int idProject);
  Future<Either<Failure, List<TaskReserveModel>?>> getTasks();

}
