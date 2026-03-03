import 'package:constructionflutter/app/core/enums/enums.dart';
import 'package:dio/dio.dart';

import '../../../../config/app_services.dart';
import '../../../../core/network/network_call.dart';
import '../../../../core/services/injector.dart';
import '../models/journal_model.dart';
import 'journal_client.dart';

class JournalDataSourceImpl implements JournalDataSource {
  @override
  Future<Map<String, dynamic>> addJournal(JournalModel journalModel, int projectId) async {
    final response = await injector<NetworkCall>().request(
      AppServiceApi.createJournal(projectId),
      params: journalModel.toCreateJson(), // ✅ create needs date parts
      options: Options(method: Method.post.name),
    );
    return response;
  }

  @override
  Future<Map<String, dynamic>> updateJournal(JournalModel journalModel) async {
    final id = journalModel.id;
    if (id == null || id.isEmpty) {
      throw Exception('Journal id is required for updateJournal()');
    }

    final response = await injector<NetworkCall>().request(
      AppServiceApi.updateJournal(id: id),
      params: journalModel.toUpdateJson(),
      options: Options(method: Method.patch.name),
    );
    return response;
  }

  @override
  Future<Map<String, dynamic>> addJournalPayload(Map<String, dynamic> payload, int projectId) async {
    final response = await injector<NetworkCall>().request(
      AppServiceApi.createJournal(projectId),
      params: payload,
      options: Options(method: Method.post.name),
    );
    return response;
  }

  @override
  Future<Map<String, dynamic>> updateJournalPayload(String id, Map<String, dynamic> payload) async {
    final response = await injector<NetworkCall>().request(
      AppServiceApi.updateJournal(id: id),
      params: payload,
      options: Options(method: Method.patch.name),
    );
    return response;
  }

  @override
  Future<Map<String, dynamic>> deleteJournal(String id) async {
    final response = await injector<NetworkCall>().request(
      AppServiceApi.deleteJournal(id: id),
      options: Options(method: Method.delete.name),
    );
    return response;
  }

  @override
  Future<List<JournalModel>?> getJournals(int idProject) async {
    final response = await injector<NetworkCall>().request(
      AppServiceApi.getJournals(idProject),
      options: Options(method: Method.get.name),
    );

    final data = response['data'];
    return JournalModelMapper.transformToModel(data);
  }

  @override
  Future<JournalModel?> getToday(int projectId) async {
    final response = await injector<NetworkCall>().request(
      AppServiceApi.getTodayJournal(projectId),
      options: Options(method: Method.get.name),
    );

    final data = response['data'];
    if (data == null) return null;

    return JournalModel.fromJson(Map<String, dynamic>.from(data));
  }
}