
import '../models/zone_model.dart';


abstract class ZoneDataSource {

  Future<Map<String, dynamic>> addZone(ZoneModel projectModel);
  Future<List<ZoneModel?>?> getAllZoneByProjectId(int idProject);
  Future<Map<String, dynamic>> deleteZone(int id);

}
