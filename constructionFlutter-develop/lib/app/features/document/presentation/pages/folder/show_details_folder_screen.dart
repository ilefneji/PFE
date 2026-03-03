import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../../core/routes/app_routes.dart';
import '../../../../../core/widgets/empty_data_widget.dart';
import '../../../data/models/folder_model.dart';
import '../../manager/controllers/folder_controller.dart';
import '../../widgets/file_card_widget.dart';
import '../../widgets/float_button_widget.dart';
import '../../widgets/folder_card_widget.dart';

class FolderDetailScreen extends StatelessWidget {
  final FolderModel folderModel;
  final bool fileSelectionMode;

  const FolderDetailScreen({
    required this.folderModel, 
    this.fileSelectionMode = false,
    super.key
  });

  @override
  Widget build(BuildContext context) => Scaffold(
    floatingActionButton: CustomExpandableFloatButton(
      newFilePath: AppRoutes.ADD_FILE,
      newFolderPath: AppRoutes.ADD_FOLDER,
      idFolder: folderModel.id,
      slug: 'document',
    ),
    appBar: AppBar(
      title: Text(folderModel.name ?? 'Document Details'),
    ),
    body: GetBuilder<FolderController>(
      builder: (controller) {
        final FolderModel? folder = controller.findFolderById(folderModel.id);
        return FolderDetailContent(
          folderModel: folder ?? folderModel,
          fileSelectionMode: fileSelectionMode,
        );
      },
    ),
  );
}

class FolderDetailContent extends StatelessWidget {
  final FolderModel folderModel;
  final bool fileSelectionMode;

  const FolderDetailContent({
    required this.folderModel, 
    this.fileSelectionMode = false,
    super.key
  });

  @override
  Widget build(BuildContext context) {
    final hasFolders = folderModel.subfolders?.isNotEmpty ?? false;
    final hasFiles = folderModel.files?.isNotEmpty ?? false;

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (!hasFolders && !hasFiles)
            SizedBox(
              height: MediaQuery.of(context).size.height,
              child: const Center(
                child: EmptyDataMessage(
                  title: 'Veuillez utiliser le bouton « + » situé dans le coin inférieur droit pour créer un dossier ou un fichier.',
                ),
              ),
            )
          else ...[
            ...folderModel.subfolders
                ?.map((subfolder) => Padding(
              padding: const EdgeInsets.only(bottom: 8.0),
              child: FolderCardWidget(folderModel: subfolder),
            ),)
                .toList() ??
                [],
            ...folderModel.files
                ?.map((file) => Padding(
              padding: const EdgeInsets.only(bottom: 8.0),
              child: FileCardWidget(
                fileModel: file,
                // Pass fileSelectionMode to FileCardWidget
              ),
            ))
                .toList() ??
                [],
          ],
        ],
      ),
    );
  }
}
