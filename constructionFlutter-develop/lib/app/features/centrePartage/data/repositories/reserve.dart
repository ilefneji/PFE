import 'package:dartz/dartz.dart';

import '../../../../core/network/failures.dart';
import '../models/gallery_model.dart';
import '../models/taskControl_model.dart';


abstract class CentrePartageRepository {

  Future<Either<Failure, List<GalleryModel>?>> getGallery(int idProject);
  Future<Either<Failure, List<ControlTaskModel>?>> getReferences();

}
