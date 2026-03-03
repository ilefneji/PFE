import 'package:dartz/dartz.dart';

import '../../../../core/network/failures.dart';
import '../models/journal_model.dart';

abstract class JournalRepository {
  Future<Either<Failure, Map<String, dynamic>>> addJournal(
    JournalModel journalModel,
    int projectId,
  );

  Future<Either<Failure, Map<String, dynamic>>> updateJournal(
    JournalModel journalModel,
  );

  Future<Either<Failure, Map<String, dynamic>>> deleteJournal(String id);

  Future<Either<Failure, List<JournalModel>?>> getJournals(int idProject);

  // ✅ payload-only
  Future<Either<Failure, JournalModel?>> addJournalPayload(
    Map<String, dynamic> payload,
    int projectId,
  );

  Future<Either<Failure, JournalModel?>> updateJournalPayload(
    String id,
    Map<String, dynamic> payload,
  );

  // ✅ NEW: today
  Future<Either<Failure, JournalModel?>> getToday(int projectId);
}