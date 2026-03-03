import '../models/journal_model.dart';

abstract class JournalDataSource {
  Future<Map<String, dynamic>> addJournal(
    JournalModel journalModel,
    int projectId,
  );

  Future<Map<String, dynamic>> updateJournal(
    JournalModel journalModel,
  );

  Future<Map<String, dynamic>> deleteJournal(
    String id,
  );

  Future<List<JournalModel>?> getJournals(
    int idProject,
  );

  // ✅ payload-only create/update
  Future<Map<String, dynamic>> addJournalPayload(
    Map<String, dynamic> payload,
    int projectId,
  );

  Future<Map<String, dynamic>> updateJournalPayload(
    String id,
    Map<String, dynamic> payload,
  );

  // ✅ NEW
  Future<JournalModel?> getToday(int projectId);
}