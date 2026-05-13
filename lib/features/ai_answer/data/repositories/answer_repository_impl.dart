import 'package:dartz/dartz.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/answer.dart';
import '../../domain/repositories/answer_repository.dart';
import '../datasources/gemini_datasource.dart';

class AnswerRepositoryImpl implements AnswerRepository {
  final GeminiDataSource geminiDataSource;

  AnswerRepositoryImpl({required this.geminiDataSource});

  @override
  Future<Either<Failure, Answer>> getAnswer(String questionText, String questionId) async {
    try {
      final answer = await geminiDataSource.getAnswerForQuestion(questionText, questionId);
      return Right(answer);
    } on GeminiException catch (e) {
      return Left(GeminiFailure(e.message));
    } catch (e) {
      return Left(GeminiFailure(e.toString()));
    }
  }
}
