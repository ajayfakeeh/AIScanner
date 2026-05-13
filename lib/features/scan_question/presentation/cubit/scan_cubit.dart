import 'dart:io';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/usecases/process_ocr.dart';
import 'scan_state.dart';

class ScanCubit extends Cubit<ScanState> {
  final ProcessOCR processOCR;

  ScanCubit({required this.processOCR}) : super(const ScanState.initial());

  Future<void> scanImage(File file) async {
    print('Starting scan for file: ${file.path}');
    emit(const ScanState.loading());
    final result = await processOCR(file);
    result.fold(
      (failure) {
        print('Scan failed: ${failure.message}');
        emit(ScanState.error(failure.message));
      },
      (questions) {
        print('Scan success: ${questions.length} questions found');
        emit(ScanState.success(questions));
      },
    );
  }

  void reset() {
    emit(const ScanState.initial());
  }
}
