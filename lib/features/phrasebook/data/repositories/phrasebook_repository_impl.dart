import 'package:dartz/dartz.dart';
import '../../../../core/errors/exceptions.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/entities/phrase.dart';
import '../../domain/repositories/phrasebook_repository.dart';
import '../datasources/phrasebook_local_datasource.dart';
import '../models/phrase_model.dart';

class PhrasebookRepositoryImpl implements PhrasebookRepository {
  final PhrasebookLocalDataSource localDataSource;

  PhrasebookRepositoryImpl({required this.localDataSource});

  @override
  Future<Either<Failure, List<Phrase>>> getPhrases({
    String? categoryId,
    String? searchQuery,
  }) async {
    try {
      var phrases = await localDataSource.getPhrases();

      // Apply category filter
      if (categoryId != null && categoryId != 'all') {
        if (categoryId == 'favorite') {
          phrases = phrases.where((p) => p.isFavorite).toList();
        } else {
          phrases = phrases.where((p) => p.categoryId == categoryId).toList();
        }
      }

      // Apply search filter
      if (searchQuery != null && searchQuery.isNotEmpty) {
        final query = searchQuery.toLowerCase();
        phrases = phrases.where((p) {
          return p.sourceText.toLowerCase().contains(query) ||
              p.translatedText.toLowerCase().contains(query);
        }).toList();
      }

      // Sort by timestamp (newest first)
      phrases.sort((a, b) => b.timestamp.compareTo(a.timestamp));

      return Right(phrases.map((model) => model.toEntity()).toList());
    } on CacheException catch (e) {
      return Left(CacheFailure(e.message));
    } catch (e) {
      return Left(CacheFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> addPhrase(Phrase phrase) async {
    try {
      final model = PhraseModel.fromEntity(phrase);
      await localDataSource.savePhrase(model);
      return const Right(null);
    } on CacheException catch (e) {
      return Left(CacheFailure(e.message));
    } catch (e) {
      return Left(CacheFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> deletePhrase(String id) async {
    try {
      await localDataSource.deletePhrase(id);
      return const Right(null);
    } on CacheException catch (e) {
      return Left(CacheFailure(e.message));
    } catch (e) {
      return Left(CacheFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Phrase>> toggleFavorite(String id) async {
    try {
      final model = await localDataSource.toggleFavorite(id);
      return Right(model.toEntity());
    } on CacheException catch (e) {
      return Left(CacheFailure(e.message));
    } catch (e) {
      return Left(CacheFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> clearAll() async {
    try {
      await localDataSource.clearAll();
      return const Right(null);
    } on CacheException catch (e) {
      return Left(CacheFailure(e.message));
    } catch (e) {
      return Left(CacheFailure(e.toString()));
    }
  }
}
