import '../../domain/models/task_reserve_model.dart';
import '../models/reserve_model.dart';
import 'package:constructionflutter/app/features/activity/data/models/activity.dart';

abstract class ReserveDataSource {

  Future<Map<String, dynamic>> addReserve(ReserveModel projectModel);
  Future<List<ReserveModel?>?> getAllReservesById(int idProject);
  Future<List<TaskReserveModel>?> getTasks();

}
