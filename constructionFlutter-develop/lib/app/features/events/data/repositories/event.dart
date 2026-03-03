import 'package:dartz/dartz.dart';

import '../../../../core/network/failures.dart';
import '../models/event_model.dart';
import '../models/objection_model.dart';
import '../models/control_rapport_model.dart';
import '../models/pv_model.dart';


abstract class EventRepository {

  Future<Either<Failure, Map<String, dynamic>>> addEvent(EventModel eventModel);
  Future<Either<Failure, Map<String, dynamic>>> addEventRapport(EventRapportModel pvModel);
  Future<Either<Failure, Map<String, dynamic>>> addPv(PvModel pvModel);
  Future<Either<Failure, Map<String, dynamic>>> addObjection(ObjectionModel pvModel);
  Future<Either<Failure, Map<String, dynamic>>> approvedPv(int userId ,int pvId);
  Future<Either<Failure, List<EventModel>?>> getAllEventsByIdProject(int idProject);
  Future<Either<Failure, List<EventModel>?>> getAllEventsByIdUser(int idUser);
  Future<Either<Failure, EventModel?>> getEventById(int idEvent);
  Future<Either<Failure, List<EventRapportModel?>?>> getAllEventRapportByEventId(int eventId);
  Future<Either<Failure, List<PvModel?>?>> getAllPvByEventId(int eventId);
  Future<Either<Failure, EventRapportModel?>> getPvById(int pvId);

}
