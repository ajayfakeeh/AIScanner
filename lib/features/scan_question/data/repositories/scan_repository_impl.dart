import 'dart:io';
import 'package:dartz/dartz.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/question.dart';
import '../../domain/repositories/scan_repository.dart';
import '../datasources/ocr_datasource.dart';

class ScanRepositoryImpl implements ScanRepository {
  final OCRDataSource ocrDataSource;

  ScanRepositoryImpl({required this.ocrDataSource});

  @override
  Future<Either<Failure, List<Question>>> processQuestionPaper(File file) async {
    try {
      final text = await ocrDataSource.extractTextFromImage(file);
      final questions = _parseQuestions(text);
      return Right(questions);
    } on OCRException catch (e) {
      return Left(OCRFailure(e.message));
    } catch (e) {
      return Left(OCRFailure(e.toString()));
    }
  }

  List<Question> _parseQuestions(String text) {
    // Simple heuristic: split by question numbers (e.g. "1.", "2.", "Q1", etc.)
    // For now, let's just split by new lines and group some
    final List<Question> questions = [];
    final lines = text.split('\n');
    
    String currentText = "";
    String? currentId;

    for (var line in lines) {
      line = line.trim();
      if (line.isEmpty) continue;

      // Look for question markers like "1.", "2.", "Q1:", "(1)"
      final match = RegExp(r'^(\d+[\.\)]|Q\d+[:\.]|\(\d+\))').firstMatch(line);
      
      if (match != null) {
        if (currentText.isNotEmpty) {
          questions.add(Question(
            id: DateTime.now().millisecondsSinceEpoch.toString() + currentId.toString(),
            text: currentText.trim(),
            questionNumber: currentId,
          ));
        }
        currentId = match.group(0)?.replaceAll(RegExp(r'[\.\)\(: ]'), '');
        currentText = line.replaceFirst(match.group(0)!, '').trim();
      } else {
        currentText += " $line";
      }
    }

    if (currentText.isNotEmpty) {
      questions.add(Question(
        id: DateTime.now().millisecondsSinceEpoch.toString() + (currentId ?? 'final'),
        text: currentText.trim(),
        questionNumber: currentId,
      ));
    }

    // If no numbered questions found, return the whole text as one question
    if (questions.isEmpty && text.isNotEmpty) {
      questions.add(Question(
        id: '1',
        text: text.trim(),
        questionNumber: '1',
      ));
    }

    return questions;
  }
}
