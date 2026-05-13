import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/answer.dart';
import '../repositories/answer_repository.dart';

class GetAIAnswer implements UseCase<Answer, AnswerParams> {
  final AnswerRepository repository;

  GetAIAnswer(this.repository);

  @override
  Future<Either<Failure, Answer>> call(AnswerParams params) async {
    return await repository.getAnswer(params.questionText, params.questionId);
  }
}

class AnswerParams extends Equatable {
  final String questionText;
  final String questionId;

  const AnswerParams({required this.questionText, required this.questionId});

  @override
  List<Object?> get props => [questionText, questionId];
}
