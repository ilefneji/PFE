import 'package:dartz/dartz.dart';

import '../../../../core/helpers/failure_helper.dart';
import '../../../../core/network/failures.dart';
import '../../../../core/network/network_info.dart';
import '../data_sources/event_client_impl.dart';
import '../models/event_model.dart';
import '../models/objection_model.dart';
import '../models/control_rapport_model.dart';
import '../models/pv_model.dart';
import 'event.dart';

class EventRepoImpl implements EventRepository {
  NetworkInfo networkInfo;
  EventDataSourceImpl eventDataSource;

  EventRepoImpl({
    required this.networkInfo,
    required this.eventDataSource,
  });

  @override
  Future<Either<Failure, Map<String, dynamic>>> addEvent(
          EventModel eventModel) =>
      FailureHelper.instance(
        method: () async => await eventDataSource.addEvent(eventModel),
        networkInfo: networkInfo,
      );

  @override
  Future<Either<Failure, Map<String, dynamic>>> addObjection(
          ObjectionModel objectionModel) =>
      FailureHelper.instance(
        method: () async => await eventDataSource.addObjection(objectionModel),
        networkInfo: networkInfo,
      );

  @override
  Future<Either<Failure, Map<String, dynamic>>> addEventRapport(
          EventRapportModel eventRapportModel) =>
      FailureHelper.instance(
        method: () async =>
            await eventDataSource.addEventRapport(eventRapportModel),
        networkInfo: networkInfo,
      );

  @override
  Future<Either<Failure, Map<String, dynamic>>> addPv(PvModel pvModel) =>
      FailureHelper.instance(
        method: () async => await eventDataSource.addPv(pvModel),
        networkInfo: networkInfo,
      );

  @override
  Future<Either<Failure, Map<String, dynamic>>> approvedPv(
          int userId, int pvId) =>
      FailureHelper.instance(
        method: () async => await eventDataSource.approvedPv(userId, pvId),
        networkInfo: networkInfo,
      );

  @override
  Future<Either<Failure, List<EventModel>?>> getAllEventsByIdProject(
          int idProject) =>
      FailureHelper.instance(
        method: () async =>
            await eventDataSource.getAllEventsByIdProject(idProject),
        networkInfo: networkInfo,
      );

  @override
  Future<Either<Failure, List<EventModel>?>> getAllEventsByIdUser(int idUser) =>
      FailureHelper.instance(
        method: () async => await eventDataSource.getAllEventsByIdUser(idUser),
        networkInfo: networkInfo,
      );

  @override
  Future<Either<Failure, EventModel?>> getEventById(int idEvent) =>
      FailureHelper.instance(
        method: () async => await eventDataSource.getEventById(idEvent),
        networkInfo: networkInfo,
      );

  @override
  Future<Either<Failure, List<EventRapportModel>?>> getAllEventRapportByEventId(
          int userId) =>
      FailureHelper.instance(
        method: () async =>
            await eventDataSource.getAllEventRapportByEventId(userId),
        networkInfo: networkInfo,
      );

  @override
  Future<Either<Failure, List<PvModel>?>> getAllPvByEventId(
          int userId) =>
      FailureHelper.instance(
        method: () async => await eventDataSource.getAllPvByEventId(userId),
        networkInfo: networkInfo,
      );

  @override
  Future<Either<Failure, EventRapportModel?>> getPvById(int pvId) =>
      FailureHelper.instance(
        method: () async => await eventDataSource.getPvById(pvId),
        networkInfo: networkInfo,
      );
}
