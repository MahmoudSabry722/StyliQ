import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:styliq/core/network/ai_exception.dart';
import 'package:styliq/features/ai/data/ai_service.dart';
import 'package:styliq/features/ai/data/occasions.dart';
import 'package:styliq/features/ai/data/recommend_payload.dart';
import 'package:styliq/features/ai/data/weather_advice.dart';
import 'package:styliq/features/ai/models/garment_analysis_result.dart';
import 'package:styliq/features/ai/models/outfit_suggestion.dart';
import 'package:styliq/features/profile/models/style_profile.dart';
import 'package:styliq/features/stylist/cubit/stylist_cubit.dart';
import 'package:styliq/features/wardrobe/models/clothing_item.dart';
import 'package:styliq/features/weather/cubit/weather_cubit.dart';
import 'package:styliq/features/weather/data/weather_repository.dart';
import 'package:styliq/features/weather/data/weather_snapshot.dart';

/// Logic tests for the AI integration (no network, no widgets): response
/// parsing, request building, error mapping and the StylistCubit.

ClothingItem _item(
  int? id,
  String name,
  String category,
  String hex, {
  String color = '',
  String occasion = '',
}) =>
    ClothingItem(
      id: id,
      uuid: 'u$id',
      categoryId: 1,
      categorySlug: category,
      name: name,
      colorName: color,
      colorHex: hex,
      occasion: occasion,
      imagePath: 'x.jpg',
    );

DioException _badResponse(int code, [Object? body]) {
  final options = RequestOptions(path: '/x');
  return DioException(
    requestOptions: options,
    type: DioExceptionType.badResponse,
    response: Response(requestOptions: options, statusCode: code, data: body),
  );
}

class _FakeAi extends AiService {
  _FakeAi(this.handler);
  Future<RecommendResult> Function(Map<String, dynamic>) handler;
  Map<String, dynamic>? lastRequest;
  int calls = 0;

  @override
  Future<RecommendResult> recommend(Map<String, dynamic> request) {
    calls++;
    lastRequest = request;
    return handler(request);
  }
}

RecommendResult _result(List<List<int>> ids) => RecommendResult(
      geminiUsed: true,
      outfits: [
        for (final i in ids)
          OutfitSuggestion(
            itemIds: i,
            source: 'gemini',
            explanation: 'e',
            score: const OutfitScoreBreakdown(
                total: 90, color: 90, occasion: 90, weather: 90, style: 90),
          ),
      ],
    );

WeatherSnapshot _weather({
  double temp = 9.4,
  int code = 61,
  double wind = 12.5,
  int rain = 80,
}) =>
    WeatherSnapshot(
      placeName: 'Cairo, Egypt',
      temperatureC: temp,
      feelsLikeC: temp - 2,
      weatherCode: code,
      humidityPercent: 71,
      windKph: wind,
      rainChancePercent: rain,
      isDay: true,
      fetchedAt: DateTime(2026, 12, 9),
    );

void main() {
  group('WeatherAdvice', () {
    test('maps WMO codes to the backend condition', () {
      expect(WeatherAdvice.backendCondition(0, 5), 'clear');
      expect(WeatherAdvice.backendCondition(3, 5), 'cloudy');
      expect(WeatherAdvice.backendCondition(73, 5), 'snow');
      expect(WeatherAdvice.backendCondition(95, 5), 'rain');
      expect(WeatherAdvice.backendCondition(1, 40), 'windy');
      expect(WeatherAdvice.backendCondition(63, 60), 'rain');
    });

    test('feel labels follow the temperature', () {
      expect(WeatherAdvice.feelLabel(9.4, isArabic: false), 'Cold');
      expect(WeatherAdvice.feelLabel(9.4, isArabic: true), 'بارد');
      expect(WeatherAdvice.feelLabel(15, isArabic: false), 'Cool');
      expect(WeatherAdvice.feelLabel(22, isArabic: false), 'Mild');
      expect(WeatherAdvice.feelLabel(30, isArabic: false), 'Warm');
      expect(WeatherAdvice.feelLabel(35, isArabic: false), 'Hot');
    });

    test('hints mention a water-resistant layer only when wet', () {
      expect(WeatherAdvice.hint(9.4, 61, isArabic: false),
          contains('water-resistant'));
      expect(WeatherAdvice.hint(9.4, 61, isArabic: true), contains('مقاومة'));
      expect(WeatherAdvice.hint(35, 0, isArabic: false),
          isNot(contains('water')));
    });
  });

  group('GarmentAnalysisResult', () {
    test('parses the /analyze-garment item', () {
      final g = GarmentAnalysisResult.fromJson({
        'item': {
          'category_slug': 'tops',
          'name': 'Red Cotton Tee',
          'name_ar': 'تيشيرت',
          'item_type': 'Cotton Tee',
          'color_name': 'Brick Red',
          'color_name_ar': 'أحمر',
          'color_hex': '#c72827',
          'material': 'Cotton',
          'pattern': 'Solid',
          'season': 'All-Season',
          'style': 'Relaxed Casual',
          'occasion': 'Casual Outing, University & Campus',
        },
      });
      expect(g.name, 'Red Cotton Tee');
      expect(g.colorHex, '#C72827');
      expect(g.occasion, contains('University'));
      expect(g.categorySlug, 'tops');
    });

    test('falls back on invalid values and rejects a missing item', () {
      final bad = GarmentAnalysisResult.fromJson({
        'item': {'category_slug': 'sunglasses', 'color_hex': 'red', 'name': 5},
      });
      expect(bad.categorySlug, 'tops');
      expect(bad.colorHex, GarmentAnalysisResult.defaultHex);
      expect(bad.name, '');
      expect(
        () => GarmentAnalysisResult.fromJson({'x': 1}),
        throwsA(isA<FormatException>()),
      );
    });
  });

  group('RecommendResult', () {
    test('parses outfits and clamps scores', () {
      final r = RecommendResult.fromJson({
        'outfits': [
          {
            'item_ids': [1, 2.0, 'x'],
            'score': {
              'total': 130,
              'color': 87,
              'occasion': 100,
              'weather': 99.6,
              'style': -4,
            },
            'explanation': ' ok ',
            'source': 'gemini',
          },
        ],
        'meta': {'gemini_used': true, 'fallback_reason': null},
      });
      final o = r.outfits.single;
      expect(o.itemIds, [1, 2]);
      expect(o.fromGemini, isTrue);
      expect(o.explanation, 'ok');
      expect(o.score.total, 100);
      expect(o.score.weather, 100);
      expect(o.score.style, 0);
      expect(r.geminiUsed, isTrue);
      expect(r.fallbackReason, isNull);
    });

    test('requires "outfits"', () {
      expect(() => RecommendResult.fromJson({}),
          throwsA(isA<FormatException>()));
    });
  });

  group('Occasions', () {
    test('normalizes unknown values and localizes labels', () {
      expect(Occasions.labels.length, 11);
      expect(Occasions.normalize('Casual Elegance'), 'Casual Outing');
      expect(Occasions.normalize('Black Tie Gala'), 'Black Tie Gala');
      expect(Occasions.label('Job Interview', isArabic: true), 'مقابلة عمل');
    });
  });

  group('RecommendPayload', () {
    final wardrobe = [
      _item(1, 'White Shirt', 'tops', '#F5F5F5',
          color: 'White', occasion: 'Work & Executive, Job Interview'),
      _item(2, 'Navy Trousers', 'bottoms', '#1F2A44', color: 'Navy'),
      _item(3, 'Shades', 'sunglasses', '#000000'),
      _item(null, 'Unsaved', 'tops', '#000000'),
      _item(4, 'Weird hex', 'shoes', 'not-a-hex', occasion: ' , '),
    ];
    const style = StyleProfile(
      selectedOccasion: 'Casual Elegance',
      preferredStyles: ['Minimal'],
      avoidedColors: ['Neon'],
    );
    final weather = _weather();

    test('keeps only usable items', () {
      final ids = RecommendPayload.usableItems(wardrobe).map((i) => i.id);
      expect(ids.toList(), [1, 2, 4]);
      expect(RecommendPayload.hasOutfitBase(wardrobe), isTrue);
      expect(RecommendPayload.hasOutfitBase([wardrobe[0], wardrobe[4]]),
          isFalse);
      expect(
        RecommendPayload.hasOutfitBase([_item(9, 'D', 'dresses', '#ffffff')]),
        isTrue,
      );
    });

    test('builds the request body', () {
      final body = RecommendPayload.build(
        wardrobe: wardrobe,
        style: style,
        isArabic: true,
        count: 9,
        weather: weather,
      );
      final items = body['wardrobe'] as List;
      expect(items.length, 3);
      expect((items[0] as Map)['occasions'],
          ['Work & Executive', 'Job Interview']);
      expect((items[2] as Map)['color_hex'], '#808080');
      expect((items[2] as Map)['occasions'], isEmpty);
      expect(body['occasion'], 'Casual Outing');
      expect((body['weather'] as Map)['temp_c'], 9.4);
      expect((body['weather'] as Map)['condition'], 'rain');
      expect(body['language'], 'ar');
      expect(body['count'], 5);
      expect((body['preferences'] as Map)['avoided_colors'], ['Neon']);
      expect((body['preferences'] as Map)['mood'], 'Confident');
    });

    test('clips long mood and forwards stylist directives', () {
      final body = RecommendPayload.build(
        wardrobe: wardrobe,
        style: StyleProfile(
          mood: 'A' * 50,
          stylistDirectives: '  Pair with camel coat  ',
        ),
        isArabic: false,
      );
      final prefs = body['preferences'] as Map<String, dynamic>;
      expect((prefs['mood'] as String).length, 30);
      expect(prefs['directives'], 'Pair with camel coat');
    });

    test('omits weather when unknown and caps the wardrobe', () {
      final body = RecommendPayload.build(
          wardrobe: wardrobe, style: style, isArabic: false);
      expect(body.containsKey('weather'), isFalse);

      final big = RecommendPayload.build(
        wardrobe: [
          for (var i = 1; i <= 200; i++) _item(i, 'T$i', 'tops', '#ffffff'),
        ],
        style: style,
        isArabic: false,
      );
      expect((big['wardrobe'] as List).length, 150);
    });
  });

  group('mapDioException', () {
    AiErrorKind kind(DioException e) => mapDioException(e).kind;

    test('maps backend status codes', () {
      expect(kind(_badResponse(400, {'detail': 'invalid_image: x'})),
          AiErrorKind.invalidImage);
      expect(kind(_badResponse(401)), AiErrorKind.unauthorized);
      expect(kind(_badResponse(413)), AiErrorKind.tooLarge);
      expect(kind(_badResponse(429)), AiErrorKind.aiUnavailable);
      expect(kind(_badResponse(422, {'detail': 'not_a_garment'})),
          AiErrorKind.notAGarment);
      expect(kind(_badResponse(422, {'detail': 'wardrobe_incomplete: x'})),
          AiErrorKind.wardrobeIncomplete);
      expect(
          kind(_badResponse(422, {
            'detail': [
              {'msg': 'bad'}
            ]
          })),
          AiErrorKind.unknown);
      expect(kind(_badResponse(502, {'detail': 'ai_unavailable'})),
          AiErrorKind.aiUnavailable);
      expect(kind(_badResponse(503, {'detail': 'gemini_not_configured'})),
          AiErrorKind.notConfigured);
      expect(kind(_badResponse(503, 'html')), AiErrorKind.aiUnavailable);
      expect(kind(_badResponse(500)), AiErrorKind.server);
      expect(kind(_badResponse(404)), AiErrorKind.unknown);
    });

    test('maps transport failures', () {
      final options = RequestOptions(path: '/x');
      for (final t in [
        DioExceptionType.connectionTimeout,
        DioExceptionType.sendTimeout,
        DioExceptionType.receiveTimeout,
      ]) {
        expect(kind(DioException(requestOptions: options, type: t)),
            AiErrorKind.timeout);
      }
      expect(
        kind(DioException(
            requestOptions: options, type: DioExceptionType.connectionError)),
        AiErrorKind.network,
      );
      expect(
        kind(DioException(
            requestOptions: options, error: 'SocketException: failed')),
        AiErrorKind.network,
      );
    });

    test('every error kind has an English and an Arabic message', () {
      for (final k in AiErrorKind.values) {
        final e = AiException(k);
        expect(e.message(isArabic: false), isNotEmpty);
        expect(e.message(isArabic: true), isNotEmpty);
        expect(e.message(isArabic: true), isNot(e.message(isArabic: false)));
      }
      expect(const AiException(AiErrorKind.network).isRetryable, isTrue);
      expect(const AiException(AiErrorKind.notAGarment).isRetryable, isFalse);
      expect(const AiException(AiErrorKind.tooLarge).isRetryable, isFalse);
    });
  });

  group('StylistCubit', () {
    final full = [
      _item(1, 'Shirt', 'tops', '#F5F5F5'),
      _item(2, 'Trousers', 'bottoms', '#1F2A44'),
      _item(5, 'Loafers', 'shoes', '#1A1A1A'),
    ];
    const profile = StyleProfile(selectedOccasion: 'Job Interview');

    test('resolves suggestions against the real wardrobe', () async {
      final ai = _FakeAi((r) async => _result([
            [1, 2, 5],
            [1, 2],
          ]));
      final cubit = StylistCubit(ai: ai);
      await cubit.generate(
        wardrobe: full,
        style: profile,
        isArabic: false,
        weather: _weather(),
      );

      expect(cubit.state.status, StylistStatus.ready);
      expect(cubit.state.outfits.length, 2);
      expect(cubit.state.outfits.first.items.map((i) => i.id), [1, 2, 5]);
      expect(cubit.state.outfits.first.key, '1-2-5');
      expect(cubit.state.occasion, 'Job Interview');
      expect(ai.lastRequest!['occasion'], 'Job Interview');
      expect(ai.lastRequest!.containsKey('weather'), isTrue);
      await cubit.close();
    });

    test('fails fast, without a request, when no outfit is possible', () async {
      final ai = _FakeAi((r) async => _result([]));
      final cubit = StylistCubit(ai: ai);
      await cubit.generate(
          wardrobe: [full[0]], style: const StyleProfile(), isArabic: false);
      expect(cubit.state.status, StylistStatus.error);
      expect(cubit.state.error!.kind, AiErrorKind.wardrobeIncomplete);
      expect(ai.calls, 0);
      await cubit.close();
    });

    test('still generates without weather', () async {
      final ai = _FakeAi((r) async => _result([
            [1, 2, 5]
          ]));
      final cubit = StylistCubit(ai: ai);
      await cubit.generate(
          wardrobe: full, style: const StyleProfile(), isArabic: true);
      expect(cubit.state.status, StylistStatus.ready);
      expect(ai.lastRequest!.containsKey('weather'), isFalse);
      expect(ai.lastRequest!['language'], 'ar');
      await cubit.close();
    });

    test('shows an error, then recovers on retry', () async {
      final ai = _FakeAi(
          (r) async => throw const AiException(AiErrorKind.timeout));
      final cubit = StylistCubit(ai: ai);
      await cubit.generate(
          wardrobe: full, style: const StyleProfile(), isArabic: false);
      expect(cubit.state.status, StylistStatus.error);
      expect(cubit.state.error!.kind, AiErrorKind.timeout);

      ai.handler = (r) async => _result([
            [1, 2, 5]
          ]);
      await cubit.generate(
          wardrobe: full, style: const StyleProfile(), isArabic: false);
      expect(cubit.state.status, StylistStatus.ready);
      expect(cubit.state.error, isNull);
      await cubit.close();
    });

    test('rejects ids that are not in the wardrobe', () async {
      final ai = _FakeAi((r) async => _result([
            [1, 2, 999]
          ]));
      final cubit = StylistCubit(ai: ai);
      await cubit.generate(
          wardrobe: full, style: const StyleProfile(), isArabic: false);
      expect(cubit.state.status, StylistStatus.error);
      expect(cubit.state.error!.kind, AiErrorKind.unknown);
      await cubit.close();
    });

    test('contains unexpected exceptions', () async {
      final ai = _FakeAi((r) async => throw StateError('boom'));
      final cubit = StylistCubit(ai: ai);
      await cubit.generate(
          wardrobe: full, style: const StyleProfile(), isArabic: false);
      expect(cubit.state.status, StylistStatus.error);
      expect(cubit.state.error!.kind, AiErrorKind.unknown);
      await cubit.close();
    });

    test('reset returns to idle', () async {
      final cubit = StylistCubit(
        ai: _FakeAi((r) async => _result([
              [1, 2, 5]
            ])),
      );
      await cubit.generate(wardrobe: full, style: profile, isArabic: false);
      cubit.reset();
      expect(cubit.state.status, StylistStatus.idle);
      expect(cubit.state.outfits, isEmpty);
      await cubit.close();
    });
  });

  group('WeatherCubit & AiService safety', () {
    test('clears stale snapshot on city switch and survives repo exceptions',
        () async {
      final repo = _FakeWeatherRepo((city) async {
        if (city == 'Cairo, Egypt') return _weather();
        if (city == 'Boom') throw StateError('network boom');
        return null;
      });
      final cubit = WeatherCubit(repo);

      await cubit.refresh();
      expect(cubit.state.status, WeatherStatus.ready);
      expect(cubit.state.city, WeatherCubit.defaultCity);
      expect(cubit.state.snapshot, isNotNull);

      await cubit.load('Boom');
      expect(cubit.state.status, WeatherStatus.unavailable);
      expect(cubit.state.city, 'Boom');
      expect(cubit.state.snapshot, isNull);

      await cubit.close();
    });

    test('analyzeGarment rejects empty bytes cleanly', () async {
      final ai = AiService();
      await expectLater(
        ai.analyzeGarment(Uint8List(0)),
        throwsA(
          isA<AiException>()
              .having((e) => e.kind, 'kind', AiErrorKind.invalidImage),
        ),
      );
    });

    test('attaches Firebase bearer token from tokenProvider to AI requests',
        () async {
      final dio = Dio();
      RequestOptions? captured;
      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            captured = options;
            handler.resolve(
              Response(
                requestOptions: options,
                statusCode: 200,
                data: {
                  'outfits': [
                    {
                      'item_ids': [1, 2],
                      'score': {
                        'total': 90,
                        'color': 90,
                        'occasion': 90,
                        'weather': 90,
                        'style': 90,
                      },
                      'explanation': 'ok',
                      'source': 'rules',
                    },
                  ],
                  'meta': {'gemini_used': false},
                },
              ),
            );
          },
        ),
      );

      final ai = AiService(
        dio: dio,
        tokenProvider: () async => 'firebase-jwt-123',
      );
      await ai.recommend({'wardrobe': []});
      expect(captured?.headers['Authorization'], 'Bearer firebase-jwt-123');
    });
  });
}

class _FakeWeatherRepo extends WeatherRepository {
  _FakeWeatherRepo(this.handler);
  final Future<WeatherSnapshot?> Function(String city) handler;

  @override
  Future<WeatherSnapshot?> fetchForCity(String city) => handler(city);
}
