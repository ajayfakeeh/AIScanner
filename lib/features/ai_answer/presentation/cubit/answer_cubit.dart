import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/usecases/get_ai_answer.dart';
import 'answer_state.dart';

class AnswerCubit extends Cubit<AnswerState> {
  final GetAIAnswer getAIAnswer;

  AnswerCubit({required this.getAIAnswer}) : super(const AnswerState.initial());

  Future<void> fetchAnswer(String questionText, String questionId) async {
    emit(const AnswerState.loading());
    final result = await getAIAnswer(AnswerParams(
      questionText: questionText,
      questionId: questionId,
    ));
    result.fold(
      (failure) => emit(AnswerState.error(failure.message)),
      (answer) => emit(AnswerState.success(answer)),
    );
  }
}
