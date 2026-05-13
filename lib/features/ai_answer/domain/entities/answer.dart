import 'package:equatable/equatable.dart';

class Answer extends Equatable {
  final String questionId;
  final String answerMalayalam;
  final String explanationMalayalam;
  final List<String> importantPoints;
  final List<String> examples;
  final String? subject;

  const Answer({
    required this.questionId,
    required this.answerMalayalam,
    required this.explanationMalayalam,
    required this.importantPoints,
    required this.examples,
    this.subject,
  });

  @override
  List<Object?> get props => [
        questionId,
        answerMalayalam,
        explanationMalayalam,
        importantPoints,
        examples,
        subject,
      ];
}
