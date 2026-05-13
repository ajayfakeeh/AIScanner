import 'package:freezed_annotation/freezed_annotation.dart';
import '../../domain/entities/answer.dart';

part 'answer_state.freezed.dart';

@freezed
class AnswerState with _$AnswerState {
  const factory AnswerState.initial() = _Initial;
  const factory AnswerState.loading() = _Loading;
  const factory AnswerState.success(Answer answer) = _Success;
  const factory AnswerState.error(String message) = _Error;
}
