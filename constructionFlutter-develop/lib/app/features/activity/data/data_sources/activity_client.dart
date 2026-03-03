import '../../activity.dart';
import '../models/task.dart';


abstract class ActivityDataSource {

  Future<Map<String, dynamic>> addActivity(ActivityModel projectModel);
  Future<Map<String, dynamic>> updateActivity(int activityId, ActivityModel activityModel);
  Future<List<TaskModel?>?> getAllTasks();
  Future<List<ActivityModel?>?> getAllActivityByProjectId(int idProject);


}
