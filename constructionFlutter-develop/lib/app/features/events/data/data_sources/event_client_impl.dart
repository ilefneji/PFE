import 'package:constructionflutter/app/core/enums/enums.dart';
import 'package:dio/dio.dart';

import '../../../../config/app_services.dart';
import '../../../../core/network/network_call.dart';
import '../../../../core/services/injector.dart';
import '../models/event_model.dart';
import '../models/objection_model.dart';
import '../models/control_rapport_model.dart';
import '../models/pv_model.dart';
import 'event_client.dart';

class EventDataSourceImpl implements EventDataSource {
  @override
  Future<Map<String, dynamic>> addEvent(EventModel eventModel) async {
    try {
      final response = await injector<NetworkCall>().request(
        AppServiceApi.createEvent,
        params: eventModel.toJson(),
        options: Options(
          method: Method.post.name,
        ),
      );
      return response;
    } catch (error) {
      rethrow;
    }
  }

  @override
  Future<Map<String, dynamic>> addObjection(
      ObjectionModel objectionModel) async {
    try {
      final response = await injector<NetworkCall>().request(
        AppServiceApi.addObjection,
        params: objectionModel.toJson(),
        options: Options(
          method: Method.post.name,
        ),
      );
      return response;
    } catch (error) {
      rethrow;
    }
  }

  @override
  Future<Map<String, dynamic>> approvedPv(int userId, int pvId) async {
    try {
      final response = await injector<NetworkCall>().request(
        AppServiceApi.approvedPvById(userId: userId, pvId: pvId),
        params: {
          'approved': true,
        },
        options: Options(
          method: Method.patch.name,
        ),
      );
      return response;
    } catch (error) {
      rethrow;
    }
  }

  @override
  Future<Map<String, dynamic>> addEventRapport(
      EventRapportModel pvModel) async {
    try {
      final response = await injector<NetworkCall>().request(
        AppServiceApi.createRE,
        params: pvModel.toJson(),
        options: Options(
          method: Method.post.name,
        ),
      );
      return response;
    } catch (error) {
      rethrow;
    }
  }

  @override
  Future<Map<String, dynamic>> addPv(PvModel pvModel) async {
    try {
      final response = await injector<NetworkCall>().request(
        AppServiceApi.createPv,
        params: pvModel.toJson(),
        options: Options(
          method: Method.post.name,
        ),
      );
      return response;
    } catch (error) {
      rethrow;
    }
  }

  @override
  Future<List<EventModel>?> getAllEventsByIdProject(int idProject) async {
    try {
      final response = await injector<NetworkCall>().request(
        AppServiceApi.getEventByIdProject(id: idProject),
        options: Options(
          method: Method.get.name,
        ),
      );
      final List<EventModel>? eventModels =
          EventModelMapper.transformToModel(response['data']);
      return eventModels;
    } catch (error) {
      rethrow;
    }
  }

  @override
  Future<List<EventModel>?> getAllEventsByIdUser(int idUser) async {
    try {
      final response = await injector<NetworkCall>().request(
        AppServiceApi.getEventByIdUser(id: idUser),
        options: Options(
          method: Method.get.name,
        ),
      );
      final List<EventModel>? eventModels =
          EventModelMapper.transformToModel(response['data']);
      return eventModels;
    } catch (error) {
      rethrow;
    }
  }

  @override
  Future<EventModel?> getEventById(int idEvent) async {
    try {
      final response = await injector<NetworkCall>().request(
        AppServiceApi.getEventById(id: idEvent),
        options: Options(
          method: Method.get.name,
        ),
      );
      print(response);
      final EventModel eventModel = EventModel.fromJson(response['data']);
      return eventModel;
    } catch (error) {
      rethrow;
    }
  }
  @override
  Future<List<EventRapportModel>?> getAllEventRapportByEventId(int eventId) async {
    try {
      final response = await injector<NetworkCall>().request(
        AppServiceApi.getAllEventRapportByEventId(eventId: eventId),
        options: Options(
          method: Method.get.name,
        ),
      );
      final List<EventRapportModel>? pvsModel =
      EventRapportModelMapper.transformToModel(response['data']);
      return pvsModel;
    } catch (error) {
      rethrow;
    }
  }
  @override
  Future<List<PvModel>?> getAllPvByEventId(int eventId) async {
    try {
      final response = await injector<NetworkCall>().request(
        AppServiceApi.getAllPvsByEventId(eventId: eventId),
        options: Options(
          method: Method.get.name,
        ),
      );
      final List<PvModel>? pvsModel = PvModelMapper.transformToModel(response['data']);
      return pvsModel;
    } catch (error) {
      rethrow;
    }
  }

  @override
  Future<EventRapportModel?> getPvById(int pvId) async {
    try {
      final response = await injector<NetworkCall>().request(
        AppServiceApi.getPvById(id: pvId),
        options: Options(
          method: Method.get.name,
        ),
      );
      final EventRapportModel pvModel = EventRapportModel.fromJson(response);
      return pvModel;
    } catch (error) {
      rethrow;
    }
  }
}
