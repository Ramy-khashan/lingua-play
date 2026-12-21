import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:lingua_play/core/constants/app_strings.dart';
import 'package:lingua_play/core/funcations/translation.dart';

import 'package:lingua_play/core/constants/app_constant.dart';

class AiException implements Exception {
  AiException(this.message);
  final String message;
  @override
  String toString() => message;
}

/// A file uploaded to the Gemini File API (kept by Google for 48h).
class GeminiFile {
  const GeminiFile(
      {required this.name, required this.uri, required this.mimeType});
  final String name; // "files/abc123"
  final String uri;
  final String mimeType;
}

/// Thin REST client for Google Gemini.
///
/// Models get retired over time, so every call walks a fallback list:
/// if one model is busy (429/503) or gone (404), the next one is tried.
class GeminiService {
  GeminiService({http.Client? client}) : _http = client ?? http.Client();
  final http.Client _http;

  static const _base = 'https://generativelanguage.googleapis.com';

  /// Default chain. 3.5 Flash-Lite answers in ~1.5 s (measured Dec 2026);
  /// the "-latest" aliases are slower and often busy (503); full flash has a
  /// tiny free quota, so it is the last resort.
  static List<String> get smartModels => _unique([
        Env.geminiModel,
        'gemini-3.5-flash-lite',
        'gemini-flash-lite-latest',
        'gemini-3.1-flash-lite',
        'gemini-flash-latest',
      ]);

  /// Fast + cheap first (transcription of long media).
  static List<String> get fastModels => _unique([
        'gemini-3.5-flash-lite',
        'gemini-flash-lite-latest',
        Env.geminiModel,
        'gemini-flash-latest',
      ]);

  static List<String> _unique(List<String> l) =>
      l.where((m) => m.isNotEmpty).toSet().toList();

  Map<String, String> get _authHeaders {
    if (!Env.hasAi) throw AiException(AppStrings.aiNoKey.trans);
    return {'x-goog-api-key': Env.geminiApiKey};
  }

  /// Sends [parts] (text / file / youtube) and returns the model's text.
  Future<String> generate(
    List<Map<String, dynamic>> parts, {
    bool json = false,
    List<String>? models,
    Duration timeout = const Duration(seconds: 40),
    Map<String, dynamic> extraConfig = const {},
    Map<String, dynamic>? schema,
    bool interactive = false,
  }) async {
    final headers = {..._authHeaders, 'Content-Type': 'application/json'};
    final body = jsonEncode({
      'contents': [
        {'role': 'user', 'parts': parts}
      ],
      'generationConfig': {
        'temperature': json ? 0.2 : 0.3,
        if (json) 'responseMimeType': 'application/json',
        if (schema != null) 'responseSchema': schema,
        ...extraConfig,
      },
    });

    Object? lastError;
    for (final model in models ?? smartModels) {
      // Retry "busy" spikes (429/5xx) a few times before switching model.
      for (var attempt = 0; attempt < 3; attempt++) {
        http.Response res;
        try {
          res = await _http
              .post(Uri.parse('$_base/v1beta/models/$model:generateContent'),
                  headers: headers, body: body)
              .timeout(timeout);
        } on TimeoutException {
          lastError = AiException(AppStrings.aiTimeout.trans);
          break;
        } on SocketException {
          throw AiException(AppStrings.noInternet.trans);
        }

        if (res.statusCode == 200) return _extractText(res);

        lastError = AiException(_describeError(res));
        final retryable = res.statusCode == 429 || res.statusCode >= 500;
        // Someone is waiting on screen: switch model instead of sleeping.
        if (retryable && attempt < 2 && !interactive) {
          await Future.delayed(Duration(seconds: attempt == 0 ? 2 : 5));
          continue;
        }
        // 404 (model retired) / 429 / 5xx → try next model. Other errors are ours.
        if (res.statusCode == 404 || retryable) break;
        throw lastError;
      }
    }
    throw lastError ?? AiException(AppStrings.aiUnavailable.trans);
  }

  String _extractText(http.Response res) {
    final body = jsonDecode(utf8.decode(res.bodyBytes)) as Map<String, dynamic>;
    final candidates = body['candidates'] as List?;
    if (candidates == null || candidates.isEmpty) {
      throw AiException(AppStrings.aiNoReply.trans);
    }
    final parts = (candidates.first['content']?['parts'] as List?) ?? [];
    final text = parts
        .where((p) => p['thought'] != true)
        .map((p) => p['text'] ?? '')
        .join()
        .trim();
    if (text.isEmpty) throw AiException(AppStrings.aiNoReply.trans);
    return text;
  }

  String _describeError(http.Response res) {
    if (res.statusCode == 429) {
      return AppStrings.aiRateLimit.trans;
    }
    final raw = utf8.decode(res.bodyBytes);
    var msg = raw;
    try {
      msg = (jsonDecode(raw)['error']?['message'] as String?) ?? raw;
    } catch (_) {}
    if (msg.length > 220) msg = msg.substring(0, 220);
    return 'Gemini error ${res.statusCode}: $msg';
  }

  Future<String> text(String prompt) => generate([
        {'text': prompt}
      ]);

  /// JSON answer. With [schema] Gemini is forced to return exactly that
  /// shape; without it, one retry is made if the JSON comes back broken.
  Future<Map<String, dynamic>> json(String prompt,
      {Duration timeout = const Duration(seconds: 40),
      Map<String, dynamic>? schema}) async {
    for (var attempt = 0;; attempt++) {
      final raw = await generate([
        {'text': prompt}
      ], json: true, timeout: timeout, schema: schema);
      try {
        return decodeJsonObject(raw);
      } on FormatException {
        if (attempt >= 1) throw AiException(AppStrings.aiBadReply.trans);
      }
    }
  }

  /// For things a user is waiting for (tapping a word). Gemini's latency
  /// has a long tail (1.5 s usually, 10 s+ when busy), so slow requests are
  /// "hedged": after [hedgeAfter] the same model is asked again (it usually
  /// lands on another server), and after twice that the next model too.
  /// Whichever answers first wins.
  Future<Map<String, dynamic>> quickJson(String prompt,
      {Map<String, dynamic>? schema,
      Duration hedgeAfter = const Duration(milliseconds: 2500),
      Duration timeout = const Duration(seconds: 25),
      double temperature = 0.2}) async {
    final models = smartModels;
    Future<Map<String, dynamic>> ask(List<String> chain) async {
      final raw = await generate(
          [
            {'text': prompt}
          ],
          json: true,
          models: chain,
          schema: schema,
          timeout: timeout,
          interactive: true,
          extraConfig: {'temperature': temperature});
      return decodeJsonObject(raw);
    }

    final done = Completer<Map<String, dynamic>>();
    Object? firstError;
    var pending = 0;
    void start(List<String> chain) {
      pending++;
      ask(chain).then((v) {
        if (!done.isCompleted) done.complete(v);
      }, onError: (Object e) {
        firstError ??= e;
        if (--pending == 0 && !done.isCompleted) {
          done.completeError(firstError!);
        }
      });
    }

    start(models);
    Future.delayed(hedgeAfter, () {
      if (!done.isCompleted) start(models);
    });
    if (models.length > 1) {
      Future.delayed(hedgeAfter * 2, () {
        if (!done.isCompleted) start(models.sublist(1));
      });
    }
    return done.future;
  }

  static Map<String, dynamic> decodeJsonObject(String raw) {
    raw = raw
        .replaceAll(RegExp(r'^```(json)?', multiLine: true), '')
        .replaceAll('```', '')
        .trim();
    final decoded = jsonDecode(raw);
    if (decoded is Map<String, dynamic>) return decoded;
    if (decoded is List && decoded.isNotEmpty && decoded.first is Map) {
      return Map<String, dynamic>.from(decoded.first as Map);
    }
    throw AiException(AppStrings.aiBadShape.trans);
  }

  // ------------------------------------------------------------ File API

  /// Uploads a (possibly huge) file by streaming it, then waits until
  /// Gemini finished processing it.
  Future<GeminiFile> uploadFile(
    File file, {
    required String mimeType,
    void Function(double progress)? onProgress,
  }) async {
    final length = await file.length();
    final start = await _http.post(
      Uri.parse('$_base/upload/v1beta/files'),
      headers: {
        ..._authHeaders,
        'X-Goog-Upload-Protocol': 'resumable',
        'X-Goog-Upload-Command': 'start',
        'X-Goog-Upload-Header-Content-Length': '$length',
        'X-Goog-Upload-Header-Content-Type': mimeType,
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
        'file': {'display_name': file.uri.pathSegments.last}
      }),
    );
    final uploadUrl = start.headers['x-goog-upload-url'];
    if (start.statusCode != 200 || uploadUrl == null) {
      throw AiException(AppStrings.aiUploadFailed
          .transNamed({'reason': _describeError(start)}));
    }

    final req = http.StreamedRequest('POST', Uri.parse(uploadUrl))
      ..contentLength = length
      ..headers.addAll({
        'X-Goog-Upload-Offset': '0',
        'X-Goog-Upload-Command': 'upload, finalize',
      });
    var sent = 0;
    file.openRead().listen(
      (chunk) {
        req.sink.add(chunk);
        sent += chunk.length;
        onProgress?.call(sent / length);
      },
      onDone: req.sink.close,
      onError: req.sink.addError,
      cancelOnError: true,
    );
    final res = await http.Response.fromStream(await _http.send(req));
    if (res.statusCode != 200) {
      throw AiException(AppStrings.aiUploadFailed
          .transNamed({'reason': _describeError(res)}));
    }
    final f = (jsonDecode(res.body) as Map<String, dynamic>)['file']
        as Map<String, dynamic>;
    final gf = GeminiFile(
      name: f['name'] as String,
      uri: f['uri'] as String,
      mimeType: (f['mimeType'] as String?) ?? mimeType,
    );
    await _waitActive(gf, f['state'] as String?);
    return gf;
  }

  Future<void> _waitActive(GeminiFile f, String? state) async {
    final deadline = DateTime.now().add(const Duration(minutes: 10));
    while (state != 'ACTIVE') {
      if (state == 'FAILED') {
        throw AiException(AppStrings.aiCantReadVideo.trans);
      }
      if (DateTime.now().isAfter(deadline)) {
        throw AiException(AppStrings.aiVideoSlow.trans);
      }
      await Future.delayed(const Duration(seconds: 4));
      final res = await _http.get(Uri.parse('$_base/v1beta/${f.name}'),
          headers: _authHeaders);
      if (res.statusCode != 200) throw AiException(_describeError(res));
      state =
          (jsonDecode(res.body) as Map<String, dynamic>)['state'] as String?;
    }
  }

  Future<void> deleteFile(GeminiFile f) async {
    try {
      await _http.delete(Uri.parse('$_base/v1beta/${f.name}'),
          headers: _authHeaders);
    } catch (_) {/* expires by itself after 48h */}
  }
}
