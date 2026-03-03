
import '../../../events/data/models/control_rapport_model.dart';
import '../../../events/data/models/pv_model.dart';


abstract class EventRapportDataSource {

  Future<List<EventRapportModel?>?> getAllRapportByProjectId(int idProject);
  Future<List<PvModel?>?> getAllPvCommentByProjectId(int idProject);


}
