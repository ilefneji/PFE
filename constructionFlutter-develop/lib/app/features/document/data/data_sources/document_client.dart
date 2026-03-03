
import '../models/document_model.dart';
import '../models/file_model.dart';
import '../models/folder_model.dart';


abstract class DocumentDataSource {

  Future<Map<String, dynamic>> addFolder(FolderModel folderModel);
  Future<Map<String, dynamic>> deleteFolder(int idFolder);
  Future<Map<String, dynamic>> updateFolder(int idFolder,String newName);
  Future<Map<String, dynamic>> addFile(FileModel fileModel);
  Future<Map<String, dynamic>> deleteFile(int idFile);
  Future<Map<String, dynamic>> updateFile(int idFile,String newName);
  Future<List<DocumentModel?>?> getTreeByProjectId(int idProject);
  Future<List<FileModel?>?> getAllFilesByFolderId(int idFolder);


}
