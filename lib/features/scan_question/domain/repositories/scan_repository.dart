import 'dart:io';
import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entities/question.dart';

abstract class ScanRepository {
  Future<Either<Failure, List<Question>>> processQuestionPaper(File file);
}
