import 'package:dartz/dartz.dart';

import '../../../../core/network/failures.dart';
import '../models/document_model.dart';
import '../models/file_model.dart';
import '../models/folder_model.dart';


abstract class DocumentRepository {

  Future<Either<Failure, Map<String, dynamic>>> addFolder(FolderModel folderModel);
  Future<Either<Failure, dynamic>> deleteFolder(int idFolder);
  Future<Either<Failure, dynamic>> updateFolder(int idFolder,String newName);
  Future<Either<Failure, Map<String, dynamic>>> addFile(FileModel fileModel);
  Future<Either<Failure, dynamic>> deleteFile(int idFile);
  Future<Either<Failure, dynamic>> updateFile(int idFile,String newName);
  Future<Either<Failure, List<DocumentModel>?>> getTreeByProjectId(int idProject);
  Future<Either<Failure, List<FileModel>?>> getAllFilesByFolderId(int idFolder);


}
