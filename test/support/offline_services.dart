import 'dart:typed_data';

import 'package:styliq/core/network/ai_exception.dart';
import 'package:styliq/features/ai/data/ai_service.dart';
import 'package:styliq/features/ai/models/garment_analysis_result.dart';
import 'package:styliq/features/ai/models/outfit_suggestion.dart';

/// Pass this to `StyliQApp(aiService:)` in widget tests so the AI features
/// never touch the network. It behaves like an offline phone.
class OfflineAiService extends AiService {
  @override
  Future<RecommendResult> recommend(Map<String, dynamic> request) async =>
      throw const AiException(AiErrorKind.network);

  @override
  Future<GarmentAnalysisResult> analyzeGarment(
    Uint8List imageBytes, {
    String filename = 'garment.jpg',
  }) async =>
      throw const AiException(AiErrorKind.network);
}
