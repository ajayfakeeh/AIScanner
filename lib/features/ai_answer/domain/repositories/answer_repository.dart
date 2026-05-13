import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entities/answer.dart';

abstract class AnswerRepository {
  Future<Either<Failure, Answer>> getAnswer(String questionText, String questionId);
}
