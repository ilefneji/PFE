import 'package:dartz/dartz.dart';
import '../../../../core/network/failures.dart';
import '../models/journal_model.dart';
import 'journal_repo.dart';
import '../datasources/journal_client_impl.dart';
import '../../../../core/network/network_info.dart';

class JournalRepoImpl implements JournalRepository {
  final NetworkInfo networkInfo;
  final JournalDataSourceImpl journalDataSource;

  JournalRepoImpl({
    required this.networkInfo,
    required this.journalDataSource,
  });

  @override
  Future<Either<Failure, JournalModel?>> addJournal(
      JournalModel journalModel, int projectId) async {
    if (!await networkInfo.isConnected) {
      return Left(const ConnectionFailure(message: 'No Internet Connection'));
    }

    try {
      final result = await journalDataSource.addJournalPayload(
        journalModel.toCreateJson(),
        projectId,
      );

      final data = result['data'];
      if (data == null) return const Right(null);

      return Right(JournalModel.fromJson(Map<String, dynamic>.from(data)));
    } catch (e) {
      return Left(ExceptionFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, JournalModel?>> updateJournal(
      JournalModel journalModel) async {
    if (!await networkInfo.isConnected) {
      return Left(const ConnectionFailure(message: 'No Internet Connection'));
    }

    try {
      final id = journalModel.id;
      if (id == null || id.isEmpty) {
        return Left(const ExceptionFailure(message: 'Journal id is required'));
      }

      final result = await journalDataSource.updateJournalPayload(
        id,
        journalModel.toUpdateJson(),
      );

      final data = result['data'];
      if (data == null) return const Right(null);

      return Right(JournalModel.fromJson(Map<String, dynamic>.from(data)));
    } catch (e) {
      return Left(ExceptionFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, Map<String, dynamic>>> deleteJournal(String id) async {
    if (!await networkInfo.isConnected) {
      return Left(const ConnectionFailure(message: 'No Internet Connection'));
    }
    try {
      final result = await journalDataSource.deleteJournal(id);
      return Right(result);
    } catch (e) {
      return Left(ExceptionFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<JournalModel>?>> getJournals(
      int idProject) async {
    if (!await networkInfo.isConnected) {
      return Left(const ConnectionFailure(message: 'No Internet Connection'));
    }
    try {
      final result = await journalDataSource.getJournals(idProject);
      return Right(result);
    } catch (e) {
      return Left(ExceptionFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, JournalModel?>> addJournalPayload(
    Map<String, dynamic> payload,
    int projectId,
  ) async {
    if (!await networkInfo.isConnected) {
      return Left(const ConnectionFailure(message: 'No Internet Connection'));
    }

    try {
      final result =
          await journalDataSource.addJournalPayload(payload, projectId);

      // NetworkCall returns something like: { "data": {...} } OR { "data": [...] }
      final data = result['data'];
      if (data == null) return const Right(null);

      if (data is Map<String, dynamic>) {
        return Right(JournalModel.fromJson(data));
      }

      if (data is Map) {
        return Right(JournalModel.fromJson(Map<String, dynamic>.from(data)));
      }

      // if backend returns directly the object (rare), fallback:
      if (result is Map<String, dynamic> && result.containsKey('id')) {
        return Right(JournalModel.fromJson(result));
      }

      return const Right(null);
    } catch (e) {
      return Left(ExceptionFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, JournalModel?>> updateJournalPayload(
    String id,
    Map<String, dynamic> payload,
  ) async {
    if (!await networkInfo.isConnected) {
      return Left(const ConnectionFailure(message: 'No Internet Connection'));
    }

    try {
      final result = await journalDataSource.updateJournalPayload(id, payload);

      final data = result['data'];
      if (data == null) return const Right(null);

      if (data is Map<String, dynamic>) {
        return Right(JournalModel.fromJson(data));
      }

      if (data is Map) {
        return Right(JournalModel.fromJson(Map<String, dynamic>.from(data)));
      }

      // fallback if backend returns directly object (rare)
      if (result is Map<String, dynamic> && result.containsKey('id')) {
        return Right(JournalModel.fromJson(result));
      }

      return const Right(null);
    } catch (e) {
      return Left(ExceptionFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, JournalModel?>> getToday(int projectId) async {
    if (!await networkInfo.isConnected) {
      return Left(const ConnectionFailure(message: 'No Internet Connection'));
    }
    try {
      final result = await journalDataSource.getToday(projectId);
      return Right(result);
    } catch (e) {
      return Left(ExceptionFailure(message: e.toString()));
    }
  }
}
