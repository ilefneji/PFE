import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import '../../../../../config/app_colors.dart';
import '../../../../../config/app_raduis.dart';
import '../../../../../config/app_text_styles.dart';
import '../../../../../core/core.dart';
import '../../../../../core/widgets/custom_avatar_widget.dart';
import '../../../../../core/widgets/custom_avatars_list.dart';
import '../../../../../core/widgets/pdf_view_widget.dart';
import '../../../data/models/control_rapport_model.dart';
import '../../../data/models/pv_model.dart';
import '../../manager/controllers/pv_controller.dart';
import '../../manager/controllers/rapport_event_controller.dart';

// Helper functions for formatting
String _formatDate(DateTime date) => DateFormat('dd/MM/yyyy HH:mm').format(date);

String _formatFileSize(dynamic size) {
  if (size == null) return '';
  
  // Convert to numeric if it's a string
  num numSize;
  if (size is String) {
    numSize = num.tryParse(size) ?? 0;
  } else {
    numSize = size as num;
  }
  
  if (numSize < 1024) return '${numSize.toStringAsFixed(0)} B';
  if (numSize < 1024 * 1024) return '${(numSize / 1024).toStringAsFixed(1)} KB';
  return '${(numSize / (1024 * 1024)).toStringAsFixed(1)} MB';
}

String _getFileExtension(String fileName) {
  return fileName.contains('.') ? fileName.split('.').last.toLowerCase() : '';
}

IconData _getFileIcon(String extension) {
  switch (extension) {
    case 'pdf':
      return Icons.picture_as_pdf;
    case 'doc':
    case 'docx':
      return Icons.description;
    case 'xls':
    case 'xlsx':
      return Icons.table_chart;
    case 'jpg':
    case 'jpeg':
    case 'png':
    case 'gif':
      return Icons.image;
    default:
      return Icons.insert_drive_file;
  }
}

class DetailPvScreen extends StatelessWidget {
  final GlobalKey<ScaffoldState> scaffoldKey = GlobalKey<ScaffoldState>();

  DetailPvScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final PVController controller = Get.find();
    final Map<String, dynamic> args = Get.arguments ?? {};
    final PvModel pvModel = args['pvModel'];
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: CustomAppBar(
        backButtonCallback: () {},
        scaffoldKey: scaffoldKey,
        title: 'Procès-verbal',
      ),
      body: Column(
        children: [
          // Scrollable content
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildPreviewWidget(pvModel),
                  const SizedBox(height: 12),
                  _buildCommentsSection(pvModel, controller),
                  const SizedBox(height: 12),
                ],
              ),
            ),
          ),
          // Fixed button at the bottom
          Column(
            children: [
              const Divider(), // Divider after content

              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Expanded(
                      child: CustomButton(
                        onPressed: () {
                          Get.to(PDFViewer(
                            id: pvModel.id,
                            isPvView: true,
                          ));
                        },
                        title: 'Visualiser',
                        color: Colors.white,
                        hasBorder: true,
                      ),
                    ),
                    const SizedBox(width: 10),
                    // Only show the button when the current user has NOT already approved the PV
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16), // Optional padding below buttons
        ],
      ),
    );
  }
}

Widget _buildPreviewWidget(PvModel pvModel) => DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.greyCard,
        borderRadius: BorderRadius.circular(AppBorderRadius.medium),
      ),
      child: Padding(
        padding: const EdgeInsets.all(10.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Aperçu',
                  style: AppTextStyles.detailProjectStyle.copyWith(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: AppColors.primaryColor,
                  ),
                ),
                const Icon(
                  Icons.edit,
                  size: 18,
                  color: Color(0xffD4D4D8),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _buildDataRow('Nom :', pvModel.nom ?? ''),
            _buildDataRow('Localisation :', pvModel.zone ?? ''),
          ],
        ),
      ),
    );

Widget _buildDataRow(String title, String description) => Padding(
      padding: const EdgeInsets.only(bottom: 10.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: AppTextStyles.detailProjectStyle.copyWith(
              fontSize: 12,
              color: AppColors.grey700,
            ),
          ),
          Text(
            description,
            maxLines: 1,
            style: AppTextStyles.detailProjectStyle.copyWith(
              fontSize: 12,
              color: AppColors.greyColor400,
              fontWeight: FontWeight.w400,
            ),
          ),
        ],
      ),
    );

Widget _buildCommentsSection(PvModel pvModel, PVController controller) =>
    (pvModel.comments != null && pvModel.comments!.isNotEmpty)
        ? DecoratedBox(
            decoration: BoxDecoration(
              color: AppColors.greyCard,
              borderRadius: BorderRadius.circular(AppBorderRadius.medium),
            ),
            child: Padding(
              padding: const EdgeInsets.all(10.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Commentaires',
                        style: AppTextStyles.detailProjectStyle.copyWith(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: AppColors.primaryColor,
                        ),
                      ),
                      Text(
                        '${pvModel.comments!.length} ${pvModel.comments!.length > 1 ? "commentaires" : "commentaire"}',
                        style: AppTextStyles.detailProjectStyle.copyWith(
                          fontSize: 12,
                          color: AppColors.grey700,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: pvModel.comments!.length,
                    separatorBuilder: (context, index) =>
                        const SizedBox(height: 8),
                    itemBuilder: (context, index) =>
                        _buildCommentItem(pvModel.comments![index], controller,context),
                  ),
                ],
              ),
            ),
          )
        : const SizedBox
            .shrink(); // Don't show anything if there are no comments

Widget _buildCommentItem(CommentModel comment, PVController controller, BuildContext context) => Container(
      padding: const EdgeInsets.all(16),
      margin: const EdgeInsets.symmetric(vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppBorderRadius.small),
        border: Border.all(color: AppColors.grey200),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // User info row with timestamp
          Row(
            children: [
              CustomAvatar(
                firstname: comment.user?.firstname,
                lastname: comment.user?.lastname,
                path: comment.user?.image?.path,
                radius: 16,
                borderWidth: 0.5,
                textColor: AppColors.primaryColor,
                borderColor: Colors.white,
              ),
              const SizedBox(width: 10),
              // User name and timestamp column
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${comment.user?.firstname} ${comment.user?.lastname}',
                      style: AppTextStyles.detailProjectStyle.copyWith(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppColors.grey800,
                      ),
                    ),
                    if (comment.dateCreated != null)
                      Text(
                        _formatDate(comment.dateCreated!),
                        style: AppTextStyles.detailProjectStyle.copyWith(
                          fontSize: 12,
                          color: AppColors.grey600,
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          // Divider
          const Divider(height: 1, thickness: 1),
          const SizedBox(height: 12),
          // Comment content
          Text(
            comment.content ?? '',
            style: AppTextStyles.detailProjectStyle.copyWith(
              fontSize: 14,
              color: AppColors.grey700,
            ),
          ),
          // Attachment section
          if (comment.file != null) _buildAttachmentSection(comment, controller, context),
        ],
      ),
    );

Widget _buildAttachmentSection(CommentModel comment, PVController controller, BuildContext context) {
  // Get all files associated with this comment
  List<CommentFileModel?> files = [];
  
  // Always add the main file if it exists
  if (comment.file != null) {
    files.add(comment.file);
  }
  
  // In the future, if you implement multiple files per comment, add them here
  // This is where you would use the listCommentIds to get all files for a comment
  
  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const SizedBox(height: 16),
      const Divider(height: 1, thickness: 1),
      const SizedBox(height: 12),
      Row(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: AppColors.grey100,
              borderRadius: BorderRadius.circular(AppBorderRadius.small),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.attach_file, size: 16, color: AppColors.primaryColor),
                const SizedBox(width: 4),
                Text(
                  files.length == 1 
                      ? '1 pièce jointe' 
                      : '${files.length} pièces jointes',
                  style: AppTextStyles.detailProjectStyle.copyWith(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: AppColors.grey700,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      const SizedBox(height: 12),
      // Build an attachment item for each file
      ...files.map((file) => 
        Padding(
          padding: const EdgeInsets.only(bottom: 8.0),
          child: _buildAttachmentItem(comment, controller, context, file),
        )
      ).toList(),
    ],
  );
}

Widget _buildAttachmentItem(CommentModel comment, PVController controller, BuildContext context, [CommentFileModel? specificFile]) {
  // Use the specific file if provided, otherwise use the comment's main file
  final CommentFileModel? fileModel = specificFile ?? comment.file;
  final String fileName = fileModel?.name ?? 'Fichier joint';
  final String fileExtension = _getFileExtension(fileName);
  final IconData fileIcon = _getFileIcon(fileExtension);
  
  // Create a ValueNotifier to track download state
  final ValueNotifier<bool> isDownloading = ValueNotifier<bool>(false);
  
  // Function to handle download with loading state
  Future<void> handleDownload() async {
    if (isDownloading.value) return; // Prevent multiple downloads
    
    isDownloading.value = true;
    try {
      await controller.downloadComment(fileModel?.path ?? '', context);
    } finally {
      isDownloading.value = false;
    }
  }
  
  return ValueListenableBuilder<bool>(
    valueListenable: isDownloading,
    builder: (context, downloading, _) {
      return Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(AppBorderRadius.small),
        child: InkWell(
          onTap: downloading ? null : handleDownload,
          borderRadius: BorderRadius.circular(AppBorderRadius.small),
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.grey100,
              borderRadius: BorderRadius.circular(AppBorderRadius.small),
              border: Border.all(color: AppColors.grey200),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppColors.primaryColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(AppBorderRadius.small),
                  ),
                  child: Icon(fileIcon, color: AppColors.primaryColor, size: 20),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        fileName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.detailProjectStyle.copyWith(
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          color: AppColors.grey800,
                        ),
                      ),
                      if (fileModel?.size != null)
                        Text(
                          _formatFileSize(fileModel!.size),
                          style: AppTextStyles.detailProjectStyle.copyWith(
                            fontSize: 12,
                            color: AppColors.grey600,
                          ),
                        ),
                      if (downloading)
                        Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: Row(
                            children: [
                              SizedBox(
                                width: 12,
                                height: 12,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  valueColor: AlwaysStoppedAnimation<Color>(AppColors.primaryColor),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                'Téléchargement...',
                                style: AppTextStyles.detailProjectStyle.copyWith(
                                  fontSize: 11,
                                  color: AppColors.primaryColor,
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
                IconButton(
                  icon: downloading 
                    ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                    : const Icon(Icons.download_rounded, color: AppColors.primaryColor),
                  tooltip: downloading ? 'Téléchargement en cours' : 'Télécharger',
                  onPressed: downloading ? null : handleDownload,
                ),
              ],
            ),
          ),
        ),
      );
    },
  );
}
