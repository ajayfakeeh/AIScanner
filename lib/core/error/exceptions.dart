class ServerException implements Exception {
  final String message;
  ServerException([this.message = 'Server Error']);
}

class CacheException implements Exception {
  final String message;
  CacheException([this.message = 'Cache Error']);
}

class OCRException implements Exception {
  final String message;
  OCRException([this.message = 'OCR Processing Error']);
}

class GeminiException implements Exception {
  final String message;
  GeminiException([this.message = 'Gemini AI Error']);
}
