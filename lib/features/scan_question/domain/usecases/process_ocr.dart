import 'dart:io';
import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/question.dart';
import '../repositories/scan_repository.dart';

class ProcessOCR implements UseCase<List<Question>, File> {
  final ScanRepository repository;

  ProcessOCR(this.repository);

  @override
  Future<Either<Failure, List<Question>>> call(File file) async {
    return await repository.processQuestionPaper(file);
  }
}
