import 'package:dartz/dartz.dart';

import '../../../../core/helpers/failure_helper.dart';
import '../../../../core/network/failures.dart';
import '../../../../core/network/network_info.dart';
import '../data_sources/document_client_impl.dart';
import '../models/document_model.dart';
import '../models/file_model.dart';
import '../models/folder_model.dart';
import 'document.dart';

class DocumentRepoImpl implements DocumentRepository {
  NetworkInfo networkInfo;
  DocumentDataSourceImpl documentDataSource;

  DocumentRepoImpl({
    required this.networkInfo,
    required this.documentDataSource,
  });

  @override
  Future<Either<Failure, Map<String, dynamic>>> addFolder(FolderModel folderModel) => FailureHelper.instance(
        method: () async => await documentDataSource.addFolder(folderModel),
        networkInfo: networkInfo,
      );

  @override
  Future<Either<Failure, dynamic>> deleteFolder(int idFolder) => FailureHelper.instance(
        method: () async => await documentDataSource.deleteFolder(idFolder),
        networkInfo: networkInfo,
      );

  @override
  Future<Either<Failure, dynamic>> updateFolder(int idFolder, String newName) => FailureHelper.instance(
        method: () async => await documentDataSource.updateFolder(idFolder, newName),
        networkInfo: networkInfo,
      );

  @override
  Future<Either<Failure, Map<String, dynamic>>> addFile(FileModel fileModel) => FailureHelper.instance(
        method: () async => await documentDataSource.addFile(fileModel),
        networkInfo: networkInfo,
      );

  @override
  Future<Either<Failure, dynamic>> deleteFile(int idFile) => FailureHelper.instance(
        method: () async => await documentDataSource.deleteFile(idFile),
        networkInfo: networkInfo,
      );
  @override
  Future<Either<Failure, dynamic>> updateFile(int idFile, String newName) => FailureHelper.instance(
    method: () async => await documentDataSource.updateFile(idFile, newName),
    networkInfo: networkInfo,
  );
  @override
  Future<Either<Failure, List<DocumentModel>?>> getTreeByProjectId(int idProject) => FailureHelper.instance(
        method: () async => await documentDataSource.getTreeByProjectId(idProject),
        networkInfo: networkInfo,
      );

  @override
  Future<Either<Failure, List<FileModel>?>> getAllFilesByFolderId(int idFolder) => FailureHelper.instance(
        method: () async => await documentDataSource.getAllFilesByFolderId(idFolder),
        networkInfo: networkInfo,
      );
}
