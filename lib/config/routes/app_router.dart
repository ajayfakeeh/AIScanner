import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../features/home/presentation/pages/home_page.dart';
import '../../features/scan_question/presentation/pages/scan_page.dart';
import '../../features/ai_answer/presentation/pages/answer_details_page.dart';
import '../../features/history/presentation/pages/history_page.dart';

class AppRouter {
  static final router = GoRouter(
    initialLocation: '/',
    routes: [
      GoRoute(
        path: '/',
        builder: (context, state) => const HomePage(),
      ),
      GoRoute(
        path: '/scan',
        builder: (context, state) => const ScanPage(),
      ),
      GoRoute(
        path: '/answer-details',
        builder: (context, state) {
          final extra = state.extra as Map<String, dynamic>;
          return AnswerDetailsPage(
            questionText: extra['questionText'],
            questionId: extra['questionId'],
          );
        },
      ),
      GoRoute(
        path: '/history',
        builder: (context, state) => const HistoryPage(),
      ),
    ],
  );
}
