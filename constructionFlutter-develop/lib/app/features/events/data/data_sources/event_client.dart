import '../models/event_model.dart';
import '../models/objection_model.dart';
import '../models/control_rapport_model.dart';
import '../models/pv_model.dart';


abstract class EventDataSource {

  Future<Map<String, dynamic>> addEvent(EventModel eventModel);
  Future<Map<String, dynamic>> addEventRapport(EventRapportModel pvModel);
  Future<Map<String, dynamic>> addPv(PvModel pvModel);
  Future<Map<String, dynamic>> addObjection(ObjectionModel pvModel);
  Future<Map<String, dynamic>> approvedPv(int userId ,int pvId);
  Future<List<EventModel?>?> getAllEventsByIdProject(int idProject);
  Future<List<EventModel?>?> getAllEventsByIdUser(int idUser);
  Future<EventModel?> getEventById(int idEvent);
  Future<List<EventRapportModel?>?> getAllEventRapportByEventId(int eventId);
  Future<List<PvModel?>?> getAllPvByEventId(int eventId);
  Future<EventRapportModel?> getPvById(int pvId);

}
