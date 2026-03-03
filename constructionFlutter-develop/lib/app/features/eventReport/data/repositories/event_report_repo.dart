import 'package:dartz/dartz.dart';

import '../../../../core/helpers/failure_helper.dart';
import '../../../../core/network/failures.dart';
import '../../../../core/network/network_info.dart';
import '../../../events/data/models/control_rapport_model.dart';
import '../../../events/data/models/pv_model.dart';
import '../data_sources/event_report_client_impl.dart';
import 'event_report.dart';

class EventRapportRepoImpl implements  EventRapportRepository {
  NetworkInfo networkInfo;
  EventRapportDataSourceImpl eventRapportDataSource;

  EventRapportRepoImpl({
    required this.networkInfo,
    required this.eventRapportDataSource,
  });




  @override
  Future<Either<Failure, List<EventRapportModel>?>> getAllRapportByProjectId(int idProject) => FailureHelper.instance(
    method: () async => await eventRapportDataSource.getAllRapportByProjectId(idProject),
    networkInfo: networkInfo,
  );

  @override
  Future<Either<Failure, List<PvModel>?>> getAllPvCommentByProjectId(
          int idProject) =>
      FailureHelper.instance(
        method: () async =>
            await eventRapportDataSource.getAllPvCommentByProjectId(idProject),
        networkInfo: networkInfo,
      );
}
