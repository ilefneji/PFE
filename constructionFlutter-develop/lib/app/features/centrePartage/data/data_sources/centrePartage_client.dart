import '../models/gallery_model.dart';

import '../models/taskControl_model.dart';

abstract class CentrePartageDataSource {

  Future<List<GalleryModel?>?> getGallery(int idProject);
  Future<List<ControlTaskModel>?> getReferences();

}
