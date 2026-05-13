import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:shimmer/shimmer.dart';
import '../../../../config/theme/app_theme.dart';
import '../../../../injection_container.dart';
import '../../domain/entities/answer.dart';
import '../cubit/answer_cubit.dart';
import '../cubit/answer_state.dart';

class AnswerDetailsPage extends StatefulWidget {
  final String questionText;
  final String questionId;

  const AnswerDetailsPage({
    super.key,
    required this.questionText,
    required this.questionId,
  });

  @override
  State<AnswerDetailsPage> createState() => _AnswerDetailsPageState();
}

class _AnswerDetailsPageState extends State<AnswerDetailsPage> {
  final FlutterTts _flutterTts = FlutterTts();

  @override
  void initState() {
    super.initState();
    _initTts();
  }

  void _initTts() {
    _flutterTts.setLanguage("ml-IN");
    _flutterTts.setSpeechRate(0.5);
  }

  Future<void> _speak(String text) async {
    await _flutterTts.speak(text);
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<AnswerCubit>()..fetchAnswer(widget.questionText, widget.questionId),
      child: Builder(builder: (context) {
        return Scaffold(
          appBar: AppBar(
            title: const Text('AI Answer'),
          ),
          body: BlocBuilder<AnswerCubit, AnswerState>(
            builder: (context, state) {
              return state.when(
                initial: () => const SizedBox.shrink(),
                loading: () => _buildLoadingShimmer(),
                error: (message) => Center(child: Text('Error: $message')),
                success: (answer) => _buildAnswerContent(context, answer),
              );
            },
          ),
        );
      }),
    );
  }

  Widget _buildLoadingShimmer() {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Shimmer.fromColors(
        baseColor: Colors.grey[300]!,
        highlightColor: Colors.grey[100]!,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(width: double.infinity, height: 100, color: Colors.white),
            const SizedBox(height: 16),
            Container(width: 150, height: 20, color: Colors.white),
            const SizedBox(height: 16),
            Container(width: double.infinity, height: 200, color: Colors.white),
          ],
        ),
      ),
    );
  }

  Widget _buildAnswerContent(BuildContext context, Answer answer) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildQuestionSection(context),
          const SizedBox(height: 24),
          _buildAnswerCard(context, answer),
          const SizedBox(height: 16),
          _buildExplanationCard(context, answer),
          const SizedBox(height: 16),
          _buildPointsSection(context, answer),
          const SizedBox(height: 32),
        ],
      ),
    );
  }

  Widget _buildQuestionSection(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.primaryContainer.withOpacity(0.3),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Theme.of(context).colorScheme.primary.withOpacity(0.1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Question', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
          const SizedBox(height: 8),
          Text(widget.questionText, style: const TextStyle(fontSize: 16)),
        ],
      ),
    );
  }

  Widget _buildAnswerCard(BuildContext context, Answer answer) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'ഉത്തരം (Answer)',
                  style: AppTheme.malayalamStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                IconButton(
                  onPressed: () => _speak(answer.answerMalayalam),
                  icon: const Icon(Icons.volume_up, color: Colors.deepPurple),
                ),
              ],
            ),
            const Divider(),
            const SizedBox(height: 8),
            Text(
              answer.answerMalayalam,
              style: AppTheme.malayalamStyle(fontSize: 17),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildExplanationCard(BuildContext context, Answer answer) {
    return ExpansionTile(
      initiallyExpanded: true,
      title: Text(
        'വിശദീകരണം (Explanation)',
        style: AppTheme.malayalamStyle(fontSize: 18, fontWeight: FontWeight.bold),
      ),
      children: [
        Padding(
          padding: const EdgeInsets.all(16.0),
          child: Text(
            answer.explanationMalayalam,
            style: AppTheme.malayalamStyle(fontSize: 16),
          ),
        ),
      ],
    );
  }

  Widget _buildPointsSection(BuildContext context, Answer answer) {
    if (answer.importantPoints.isEmpty) return const SizedBox.shrink();
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8.0),
          child: Text(
            'പ്രധാന പോയിന്റുകൾ (Important Points)',
            style: AppTheme.malayalamStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
        ),
        const SizedBox(height: 12),
        ...answer.importantPoints.map((point) => Padding(
          padding: const EdgeInsets.only(bottom: 8.0),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Padding(
                padding: EdgeInsets.only(top: 6.0),
                child: Icon(Icons.star, size: 12, color: Colors.amber),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  point,
                  style: AppTheme.malayalamStyle(fontSize: 15),
                ),
              ),
            ],
          ),
        )),
      ],
    );
  }
}
