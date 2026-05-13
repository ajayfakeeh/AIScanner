import 'dart:io';
import 'package:google_generative_ai/google_generative_ai.dart';
import '../../../../core/error/exceptions.dart';

abstract class OCRDataSource {
  Future<String> extractTextFromImage(File file);
}

class OCRDataSourceImpl implements OCRDataSource {
  final GenerativeModel model;

  OCRDataSourceImpl({required this.model});

  @override
  Future<String> extractTextFromImage(File file) async {
    try {
      if (file.path.toLowerCase().endsWith('.pdf')) {
        return await _extractTextFromPdf(file);
      } else {
        return await _processImageWithGemini(file);
      }
    } catch (e) {
      throw OCRException(e.toString());
    }
  }

  Future<String> _processImageWithGemini(File imageFile) async {
    final imageBytes = await imageFile.readAsBytes();

    // Detect MIME type from extension
    final ext = imageFile.path.toLowerCase().split('.').last;
    final mimeType = ext == 'png' ? 'image/png' : 'image/jpeg';

    final imagePart = DataPart(mimeType, imageBytes);
    final promptPart = TextPart(
      'Extract ALL text from this image exactly as it appears. '
      'The image is a Malayalam question paper. '
      'Preserve the Malayalam script accurately. '
      'Return ONLY the extracted text, no explanations or formatting.',
    );

    final response = await model.generateContent([
      Content.multi([promptPart, imagePart]),
    ]);

    final text = response.text;
    print('DEBUG: Gemini OCR Text Extracted: ${text?.length ?? 0} characters');

    if (text == null || text.trim().isEmpty) {
      throw OCRException('No text found in the image');
    }
    return text.trim();
  }

  Future<String> _extractTextFromPdf(File pdfFile) async {
    // Send the entire PDF to Gemini in ONE API call.
    // Gemini natively understands PDF — all pages processed at once.
    final pdfBytes = await pdfFile.readAsBytes();

    final pdfPart = DataPart('application/pdf', pdfBytes);
    final promptPart = TextPart(
      'Extract ALL text from this PDF exactly as it appears. '
      'This is a Malayalam question paper. '
      'Preserve the Malayalam script accurately across all pages. '
      'Return ONLY the extracted text, no explanations or formatting.',
    );

    final response = await model.generateContent([
      Content.multi([promptPart, pdfPart]),
    ]);

    final text = response.text;
    print('DEBUG: Gemini PDF OCR Text Extracted: ${text?.length ?? 0} characters');

    if (text == null || text.trim().isEmpty) {
      throw OCRException('No text found in the PDF');
    }
    return text.trim();
  }
}
