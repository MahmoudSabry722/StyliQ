/// Score breakdown, each 0-100 (`POST /recommend` -> `outfits[].score`).
class OutfitScoreBreakdown {
  const OutfitScoreBreakdown({
    required this.total,
    required this.color,
    required this.occasion,
    required this.weather,
    required this.style,
  });

  final int total;
  final int color;
  final int occasion;
  final int weather;
  final int style;

  factory OutfitScoreBreakdown.fromJson(Map<String, dynamic> json) {
    int n(String key) {
      final v = json[key];
      return v is num ? v.round().clamp(0, 100).toInt() : 0;
    }

    return OutfitScoreBreakdown(
      total: n('total'),
      color: n('color'),
      occasion: n('occasion'),
      weather: n('weather'),
      style: n('style'),
    );
  }
}

/// One suggested outfit: wardrobe item ids plus how it scored.
class OutfitSuggestion {
  const OutfitSuggestion({
    required this.itemIds,
    required this.score,
    required this.explanation,
    required this.source,
  });

  final List<int> itemIds;
  final OutfitScoreBreakdown score;
  final String explanation;

  /// `gemini` (proposed by the model, validated by Python) or `rules`.
  final String source;

  bool get fromGemini => source == 'gemini';

  factory OutfitSuggestion.fromJson(Map<String, dynamic> json) {
    final ids = json['item_ids'];
    final score = json['score'];
    if (ids is! List || score is! Map<String, dynamic>) {
      throw const FormatException('Malformed outfit in response.');
    }
    return OutfitSuggestion(
      itemIds: [
        for (final id in ids)
          if (id is num) id.toInt(),
      ],
      score: OutfitScoreBreakdown.fromJson(score),
      explanation: (json['explanation'] as String?)?.trim() ?? '',
      source: (json['source'] as String?) ?? 'rules',
    );
  }
}

class RecommendResult {
  const RecommendResult({
    required this.outfits,
    required this.geminiUsed,
    this.fallbackReason,
  });

  final List<OutfitSuggestion> outfits;
  final bool geminiUsed;
  final String? fallbackReason;

  factory RecommendResult.fromJson(Map<String, dynamic> json) {
    final list = json['outfits'];
    if (list is! List) {
      throw const FormatException('Recommend response has no "outfits".');
    }
    final meta = json['meta'];
    return RecommendResult(
      outfits: [
        for (final o in list)
          if (o is Map<String, dynamic>) OutfitSuggestion.fromJson(o),
      ],
      geminiUsed: meta is Map && meta['gemini_used'] == true,
      fallbackReason: meta is Map ? meta['fallback_reason'] as String? : null,
    );
  }
}
