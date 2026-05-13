import 'package:freezed_annotation/freezed_annotation.dart';
import '../../domain/entities/question.dart';

part 'scan_state.freezed.dart';

@freezed
class ScanState with _$ScanState {
  const factory ScanState.initial() = _Initial;
  const factory ScanState.loading() = _Loading;
  const factory ScanState.success(List<Question> questions) = _Success;
  const factory ScanState.error(String message) = _Error;
}
