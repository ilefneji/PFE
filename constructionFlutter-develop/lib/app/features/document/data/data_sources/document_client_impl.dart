import 'package:constructionflutter/app/core/enums/enums.dart';
import 'package:dio/dio.dart';

import '../../../../config/app_services.dart';
import '../../../../core/network/network_call.dart';
import '../../../../core/services/injector.dart';
import '../models/document_model.dart';
import '../models/file_model.dart';
import '../models/folder_model.dart';
import 'document_client.dart';

class DocumentDataSourceImpl implements DocumentDataSource {
  @override
  Future<Map<String, dynamic>> addFolder(FolderModel folderModel) async {
    try {
      final response = await injector<NetworkCall>().request(
        AppServiceApi.createFolder,
        params: folderModel.toJson(),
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
  Future<Map<String, dynamic>> deleteFolder(int idFolder) async {
    try {
      final response = await injector<NetworkCall>().request(
        AppServiceApi.deleteFolder(id: idFolder),
        options: Options(
          method: Method.delete.name,
        ),
      );
      return response;
    } catch (error) {
      rethrow;
    }
  }

  @override
  Future<Map<String, dynamic>> updateFolder(int idFolder, String newName) async {
    try {
      final response = await injector<NetworkCall>().request(
        AppServiceApi.updateFolder(id: idFolder),
        params: {
          'name': newName,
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
  Future<Map<String, dynamic>> addFile(FileModel fileModel) async {
    try {
      final response = await injector<NetworkCall>().request(
        AppServiceApi.createFile,
        params: fileModel.toJson(),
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
  Future<Map<String, dynamic>> deleteFile(int idFile) async {
    try {
      final response = await injector<NetworkCall>().request(
        AppServiceApi.deleteFile(id: idFile),
        options: Options(
          method: Method.delete.name,
        ),
      );
      return response;
    } catch (error) {
      rethrow;
    }
  }
  @override
  Future<Map<String, dynamic>> updateFile(int idFile, String newName) async {
    try {
      final response = await injector<NetworkCall>().request(
        AppServiceApi.updateFile(id: idFile),
        params: {
          'name': newName,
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
  Future<List<DocumentModel>?> getTreeByProjectId(int projectId) async {
    try {
      final response = await injector<NetworkCall>().request(
        AppServiceApi.getTreeByProjectId(projectId: projectId),
        options: Options(
          method: Method.get.name,
        ),
      );
      final List<DocumentModel>? listDocuments = DocumentModelMapper.transformToModel(response['data']);
      return listDocuments;
    } catch (error) {
      rethrow;
    }
  }

  @override
  Future<List<FileModel>?> getAllFilesByFolderId(int folderId) async {
    try {
      final response = await injector<NetworkCall>().request(
        AppServiceApi.getAllFilesByFolderId(folderId: folderId),
        options: Options(
          method: Method.get.name,
        ),
      );
      final List<FileModel>? fileList = FileModelMapper.transformToModel(response['data']);
      return fileList;
    } catch (error) {
      rethrow;
    }
  }
}
