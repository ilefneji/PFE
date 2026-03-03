import 'package:constructionflutter/app/features/centrePartage/data/repositories/reserve.dart';
import 'package:dartz/dartz.dart';

import '../../../../core/helpers/failure_helper.dart';
import '../../../../core/network/failures.dart';
import '../../../../core/network/network_info.dart';
import '../../../activity/activity.dart';
import '../data_sources/centrePartage_client_impl.dart';
import '../models/gallery_model.dart';
import '../models/taskControl_model.dart';

class CentrePartageRepoImpl implements CentrePartageRepository {
  NetworkInfo networkInfo;
  CentrePartageDataSourceImpl centrePartageDataSource;

  CentrePartageRepoImpl({
    required this.networkInfo,
    required this.centrePartageDataSource,
  });

  @override
  Future<Either<Failure, List<GalleryModel>?>> getGallery(int idProject) =>
      FailureHelper.instance(
        method: () async => await centrePartageDataSource.getGallery(idProject),
        networkInfo: networkInfo,
      );

  @override
  Future<Either<Failure, List<ControlTaskModel>?>> getReferences() =>
      FailureHelper.instance(
        method: () async => await centrePartageDataSource.getReferences(),
        networkInfo: networkInfo,
      );
}
