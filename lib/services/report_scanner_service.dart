import 'dart:io';

import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';

class ReportScannerService {
  static Future<String> extractText(File imageFile) async {
    final textRecognizer = TextRecognizer(script: TextRecognitionScript.latin);

    try {
      final inputImage = InputImage.fromFile(imageFile);

      final RecognizedText recognizedText = await textRecognizer.processImage(
        inputImage,
      );

      return recognizedText.text;
    } catch (e) {
      throw Exception("OCR failed: $e");
    } finally {
      await textRecognizer.close();
    }
  }
}
