import 'package:equatable/equatable.dart';

class Question extends Equatable {
  final String id;
  final String text;
  final String? questionNumber;
  final String? subject;

  const Question({
    required this.id,
    required this.text,
    this.questionNumber,
    this.subject,
  });

  @override
  List<Object?> get props => [id, text, questionNumber, subject];
}
