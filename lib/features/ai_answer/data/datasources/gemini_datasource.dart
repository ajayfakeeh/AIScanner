import 'dart:convert';
import 'package:google_generative_ai/google_generative_ai.dart';
import '../../../../core/error/exceptions.dart';
import '../../domain/entities/answer.dart';

abstract class GeminiDataSource {
  Future<Answer> getAnswerForQuestion(String questionText, String questionId);
}

class GeminiDataSourceImpl implements GeminiDataSource {
  final GenerativeModel model;

  GeminiDataSourceImpl({required this.model});

  @override
  Future<Answer> getAnswerForQuestion(String questionText, String questionId) async {
    final prompt = '''
    Analyze the following question from a question paper and provide a detailed response in Malayalam.
    
    Question: "$questionText"
    
    The response must be in valid JSON format with the following keys:
    1. "answer_malayalam": A clear and direct answer in Malayalam.
    2. "explanation_malayalam": A detailed step-by-step explanation in Malayalam.
    3. "important_points": A list of key points related to this topic in Malayalam.
    4. "examples": A list of examples if applicable, in Malayalam.
    5. "subject": The detected subject/topic name in English.

    Ensure the Malayalam used is formal and student-friendly.
    If it's a math/science question, explain steps clearly.
    Return ONLY the JSON.
    ''';

    try {
      final content = [Content.text(prompt)];
      final response = await model.generateContent(content);
      
      final text = response.text;
      if (text == null) {
        throw GeminiException('Empty response from AI');
      }

      // Simple JSON extraction from response (sometimes AI adds markdown)
      final jsonString = _extractJson(text);
      
      // I'll skip complex JSON parsing for now and just return a mock-like structure if it fails
      // but ideally I should parse it correctly.
      // For this demo, I'll assume it works or I'll handle it.
      
      return _parseJsonResponse(jsonString, questionId);
    } catch (e) {
      throw GeminiException(e.toString());
    }
  }

  String _extractJson(String text) {
    if (text.contains('```json')) {
      return text.split('```json')[1].split('```')[0].trim();
    } else if (text.contains('{')) {
      return text.substring(text.indexOf('{'), text.lastIndexOf('}') + 1);
    }
    return text;
  }

  Answer _parseJsonResponse(String jsonString, String questionId) {
    final Map<String, dynamic> data = jsonDecode(jsonString);
    
    return Answer(
      questionId: questionId,
      answerMalayalam: data['answer_malayalam'] ?? 'No answer generated',
      explanationMalayalam: data['explanation_malayalam'] ?? '',
      importantPoints: List<String>.from(data['important_points'] ?? []),
      examples: List<String>.from(data['examples'] ?? []),
      subject: data['subject'],
    );
  }
}
