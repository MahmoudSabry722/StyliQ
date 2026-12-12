import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';

import '../../../core/network/ai_exception.dart';
import '../../../core/network/api_config.dart';
import '../models/garment_analysis_result.dart';
import '../models/outfit_suggestion.dart';

/// Client for the StyliQ AI backend (FastAPI + Gemini, see `backend/`).
///
/// Every failure is thrown as an [AiException] so screens can show a friendly
/// message and offer a fallback (retry / manual entry / open wardrobe).
class AiService {
  AiService({
    Dio? dio,
    Future<String?> Function()? tokenProvider,
  })  : _dio = dio ?? _defaultDio(),
        _tokenProvider = tokenProvider ?? _defaultTokenProvider;

  final Dio _dio;
  final Future<String?> Function() _tokenProvider;

  static Future<String?> _defaultTokenProvider() async {
    try {
      if (Firebase.apps.isEmpty) return null;
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) return null;
      return await user.getIdToken();
    } catch (_) {
      return null;
    }
  }

  Future<Options?> _authOptions() async {
    try {
      final token = await _tokenProvider();
      if (token != null && token.isNotEmpty) {
        return Options(headers: {'Authorization': 'Bearer $token'});
      }
    } catch (_) {}
    return null;
  }

  static Dio _defaultDio() => Dio(
    BaseOptions(
      baseUrl: ApiConfig.resolvedBaseUrl,
      connectTimeout: ApiConfig.connectTimeout,
      sendTimeout: ApiConfig.sendTimeout,
      receiveTimeout: ApiConfig.receiveTimeout,
      headers: {if (ApiConfig.apiKey.isNotEmpty) 'X-API-Key': ApiConfig.apiKey},
    ),
  );

  /// Sends a garment photo; returns category, colours, material, style...
  Future<GarmentAnalysisResult> analyzeGarment(
    Uint8List imageBytes, {
    String filename = 'garment.jpg',
  }) async {
    if (imageBytes.isEmpty) {
      throw const AiException(AiErrorKind.invalidImage, 'empty image');
    }
    try {
      final isPng = filename.toLowerCase().endsWith('.png');
      final form = FormData.fromMap({
        'file': MultipartFile.fromBytes(
          imageBytes,
          filename: filename,
          contentType: DioMediaType('image', isPng ? 'png' : 'jpeg'),
        ),
      });
      final res = await _dio.post<dynamic>(
        '/analyze-garment',
        data: form,
        options: await _authOptions(),
      );
      final data = res.data;
      if (data is! Map) {
        throw const AiException(AiErrorKind.unknown, 'invalid response body');
      }
      return GarmentAnalysisResult.fromJson(Map<String, dynamic>.from(data));
    } on AiException {
      rethrow;
    } on DioException catch (e) {
      throw mapDioException(e);
    } on FormatException catch (e) {
      throw AiException(AiErrorKind.unknown, e.message);
    } catch (e) {
      throw AiException(AiErrorKind.unknown, '$e');
    }
  }

  /// Asks for outfit ideas. [request] is built by `RecommendPayload.build`.
  Future<RecommendResult> recommend(Map<String, dynamic> request) async {
    try {
      final res = await _dio.post<dynamic>(
        '/recommend',
        data: request,
        options: await _authOptions(),
      );
      final data = res.data;
      if (data is! Map) {
        throw const AiException(AiErrorKind.unknown, 'invalid response body');
      }
      return RecommendResult.fromJson(Map<String, dynamic>.from(data));
    } on AiException {
      rethrow;
    } on DioException catch (e) {
      throw mapDioException(e);
    } on FormatException catch (e) {
      throw AiException(AiErrorKind.unknown, e.message);
    } catch (e) {
      throw AiException(AiErrorKind.unknown, '$e');
    }
  }
}

/// Turns a Dio failure into an [AiException] (public so it can be unit tested).
AiException mapDioException(DioException e) {
  switch (e.type) {
    case DioExceptionType.connectionTimeout:
    case DioExceptionType.sendTimeout:
    case DioExceptionType.receiveTimeout:
    case DioExceptionType.transformTimeout:
      return AiException(AiErrorKind.timeout, e.message ?? '');
    case DioExceptionType.connectionError:
    case DioExceptionType.badCertificate:
      return AiException(AiErrorKind.network, e.message ?? '');
    case DioExceptionType.cancel:
      return const AiException(AiErrorKind.unknown, 'cancelled');
    case DioExceptionType.unknown:
      final msg = '${e.error} ${e.message ?? ''}';
      final isNet = msg.contains('SocketException') ||
          msg.contains('HandshakeException') ||
          msg.contains('HttpException') ||
          msg.contains('OSError') ||
          msg.contains('Connection refused') ||
          msg.contains('Failed host lookup');
      return AiException(
        isNet ? AiErrorKind.network : AiErrorKind.unknown,
        e.message ?? '',
      );
    case DioExceptionType.badResponse:
      final code = e.response?.statusCode ?? 0;
      final detail = _detailOf(e.response?.data);
      switch (code) {
        case 400:
          return AiException(AiErrorKind.invalidImage, detail);
        case 401:
          return AiException(AiErrorKind.unauthorized, detail);
        case 413:
          return AiException(AiErrorKind.tooLarge, detail);
        case 422:
          if (detail.startsWith('not_a_garment')) {
            return AiException(AiErrorKind.notAGarment, detail);
          }
          if (detail.startsWith('wardrobe_incomplete')) {
            return AiException(AiErrorKind.wardrobeIncomplete, detail);
          }
          return AiException(AiErrorKind.unknown, 'validation: $detail');
        case 429:
        case 502:
          return AiException(AiErrorKind.aiUnavailable, detail);
        case 503:
          return AiException(
            detail == 'gemini_not_configured'
                ? AiErrorKind.notConfigured
                : AiErrorKind.aiUnavailable,
            detail,
          );
        default:
          return AiException(
            code >= 500 ? AiErrorKind.server : AiErrorKind.unknown,
            'HTTP $code $detail',
          );
      }
  }
}

String _detailOf(Object? body) {
  if (body is Map && body['detail'] is String) {
    return body['detail'] as String;
  }
  return '';
}
