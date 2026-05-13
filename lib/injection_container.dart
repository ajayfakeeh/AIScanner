import 'package:dio/dio.dart' hide RequestOptions;
import 'package:get_it/get_it.dart';

import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/network/dio_client.dart';
import 'features/scan_question/data/datasources/ocr_datasource.dart';
import 'features/scan_question/data/repositories/scan_repository_impl.dart';
import 'features/scan_question/domain/repositories/scan_repository.dart';
import 'features/scan_question/domain/usecases/process_ocr.dart';
import 'features/scan_question/presentation/cubit/scan_cubit.dart';
import 'features/ai_answer/data/datasources/gemini_datasource.dart';
import 'features/ai_answer/data/repositories/answer_repository_impl.dart';
import 'features/ai_answer/domain/repositories/answer_repository.dart';
import 'features/ai_answer/domain/usecases/get_ai_answer.dart';
import 'features/ai_answer/presentation/cubit/answer_cubit.dart';

final sl = GetIt.instance;

Future<void> init() async {
  //! Features

  // Bloc/Cubit
  sl.registerFactory(() => ScanCubit(processOCR: sl()));
  sl.registerFactory(() => AnswerCubit(getAIAnswer: sl()));

  // Use cases
  sl.registerLazySingleton(() => ProcessOCR(sl()));
  sl.registerLazySingleton(() => GetAIAnswer(sl()));

  // Repository
  sl.registerLazySingleton<ScanRepository>(
    () => ScanRepositoryImpl(ocrDataSource: sl()),
  );
  sl.registerLazySingleton<AnswerRepository>(
    () => AnswerRepositoryImpl(geminiDataSource: sl()),
  );

  // Data sources
  sl.registerLazySingleton<OCRDataSource>(
    () => OCRDataSourceImpl(model: sl()),
  );
  sl.registerLazySingleton<GeminiDataSource>(
    () => GeminiDataSourceImpl(model: sl()),
  );

  //! Core
  sl.registerLazySingleton(() => DioClient(sl()));

  //! External
  final sharedPreferences = await SharedPreferences.getInstance();
  sl.registerLazySingleton(() => sharedPreferences);
  sl.registerLazySingleton(() => Dio());


  // Gemini Model
  const apiKey = String.fromEnvironment(
    'GEMINI_API_KEY',
    defaultValue: 'AIzaSyCyPAA5G7xyBC1jXGY__4z_5zQ151-aJe0',
  );
  final model = GenerativeModel(
    model: 'gemini-2.5-flash',
    apiKey: apiKey,
    requestOptions: const RequestOptions(apiVersion: 'v1'),
  );
  sl.registerLazySingleton(() => model);

  // Hive
  await Hive.initFlutter();
}
