import 'dart:io';

import 'package:lingua_play/core/constants/languages.dart';
import 'package:lingua_play/core/funcations/text_utils.dart';
import 'package:lingua_play/core/repository/models/models.dart';
import 'package:lingua_play/core/repository/gemini_service.dart';
import 'package:lingua_play/core/constants/app_strings.dart';
import 'package:lingua_play/core/funcations/translation.dart';

/// Progress callback: a short Arabic status line + 0..1 (null = unknown).
typedef TranscribeProgress = void Function(String status, double? fraction);

/// Makes subtitles with Gemini for videos that have none.
///
/// Long videos are split into [_chunk]-long windows (Gemini's
/// `videoMetadata` offsets), so the output never hits the token limit and
/// progress can be shown.
class Transcriber {
  Transcriber(this._ai);
  final GeminiService _ai;

  static const _chunk = Duration(minutes: 3);

  /// Gemini watches the YouTube link itself (public videos only).
  Future<List<Cue>> youtube(
    String videoId,
    Duration? duration,
    LearningLanguage lang, {
    TranscribeProgress? onProgress,
  }) =>
      _run(
        {'fileUri': 'https://www.youtube.com/watch?v=$videoId'},
        duration,
        lang,
        onProgress,
      );

  /// Uploads a video from the phone, transcribes it, then deletes the upload.
  Future<List<Cue>> localFile(
    String path,
    Duration? duration,
    LearningLanguage lang, {
    TranscribeProgress? onProgress,
  }) async {
    final file = File(path);
    final size = await file.length();
    if (size > 2000 * 1024 * 1024) {
      throw AiException(AppStrings.aiTooBig.trans);
    }
    onProgress?.call(AppStrings.aiUploading.transNamed({'percent': '0'}), 0);
    final uploaded = await _ai.uploadFile(
      file,
      mimeType: videoMimeType(path),
      onProgress: (p) => onProgress?.call(
          AppStrings.aiUploading
              .transNamed({'percent': '${(p * 100).round()}'}),
          p * 0.3),
    );
    try {
      return await _run(
        {'fileUri': uploaded.uri, 'mimeType': uploaded.mimeType},
        duration,
        lang,
        onProgress == null
            ? null
            : (s, f) => onProgress(s, f == null ? null : 0.3 + f * 0.7),
      );
    } finally {
      _ai.deleteFile(uploaded);
    }
  }

  Future<List<Cue>> _run(
    Map<String, dynamic> fileData,
    Duration? duration,
    LearningLanguage lang,
    TranscribeProgress? onProgress,
  ) async {
    // Unknown length → one request for the whole thing.
    final windows = <(Duration, Duration?)>[];
    if (duration == null || duration <= _chunk + const Duration(minutes: 1)) {
      windows.add((Duration.zero, null));
    } else {
      for (var s = Duration.zero; s < duration; s += _chunk) {
        final e = s + _chunk;
        windows.add((s, e < duration ? e : duration));
      }
    }

    final all = <Cue>[];
    for (var i = 0; i < windows.length; i++) {
      final (start, end) = windows[i];
      onProgress?.call(
        windows.length == 1
            ? AppStrings.aiListening.trans
            : AppStrings.aiPart
                .transNamed({'part': '${i + 1}', 'total': '${windows.length}'}),
        i / windows.length,
      );
      final cues = await _window(
          fileData, start, end ?? duration, clipped: end != null, lang);
      // Drop anything overlapping what the previous window already covered.
      final lastStart = all.isEmpty ? -1 : all.last.startMs;
      all.addAll(cues.where((c) => c.startMs > lastStart));
    }
    onProgress?.call(AppStrings.aiDone.trans, 1);

    final merged =
        mergeCues(all..sort((a, b) => a.startMs.compareTo(b.startMs)));
    if (merged.isEmpty) {
      throw AiException(AppStrings.aiNoSpeech
          .transNamed({'lang': 'lang_name_${lang.code}'.trans}));
    }
    return merged;
  }

  /// Transcribes [start]..[end] ([end] null = unknown length).
  Future<List<Cue>> _window(
    Map<String, dynamic> fileData,
    Duration start,
    Duration? end,
    LearningLanguage lang, {
    required bool clipped,
  }) async {
    final raw = await _ai.generate(
      [
        {
          'fileData': fileData,
          if (clipped)
            'videoMetadata': {
              'startOffset': '${start.inSeconds}s',
              'endOffset': '${end!.inSeconds}s',
            },
        },
        {
          'text': '''
Transcribe every word spoken in ${lang.englishName} in this video${clipped ? ' clip' : ''}, verbatim, with correct punctuation and capitalization.
Return ONLY JSON: {"cues":[{"start":"MM:SS.s","end":"MM:SS.s","text":"..."}]}
Timestamp format is minutes:seconds.tenths, minutes may go above 59. Examples: "0:07.5" = 7.5 seconds, "12:03.0" = 12 minutes 3 seconds, "75:40.2" = 1 hour 15 minutes 40.2 seconds.
Rules:
- One cue per sentence or short phrase (max ~14 words). Split long sentences.
- Timestamps must be precise and measured from the start of the FULL video${clipped ? ' (this clip starts at ${formatMinSec(start)} and ends at ${formatMinSec(end!)})' : ''}.
- Do not describe sounds or music, do not translate, do not summarize, skip nothing.
- If nobody speaks, return {"cues":[]}.
'''
        },
      ],
      json: true,
      models: GeminiService.fastModels,
      timeout: const Duration(minutes: 5),
      extraConfig: {
        'temperature': 0,
        'maxOutputTokens': 65536,
        'mediaResolution': 'MEDIA_RESOLUTION_LOW',
      },
    );

    final list =
        (GeminiService.decodeJsonObject(raw)['cues'] as List?) ?? const [];
    final rows = <({int? s, int? e, String t})>[];
    for (final c in list) {
      if (c is! Map) continue;
      final t = cleanCaption('${c['text'] ?? ''}').trim();
      if (t.isEmpty) continue;
      rows.add((
        s: _pickTime(c['start'], start, end, clipped),
        e: _pickTime(c['end'], start, end, clipped),
        t: t,
      ));
    }
    return repairTimes(rows, start.inMilliseconds, end?.inMilliseconds);
  }

  /// Models sometimes mix formats ("00:16:36" for 16.36 s) or answer
  /// relative to the clip. Try every reading and keep the first one that
  /// falls inside this window; null if none does.
  static int? _pickTime(
      Object? raw, Duration start, Duration? end, bool clipped) {
    final lo = start.inMilliseconds - 3000;
    final hi = end == null ? null : end.inMilliseconds + 3000;
    bool inside(int t) => t >= lo && (hi == null || t <= hi);
    for (final t in clockCandidates(raw)) {
      if (inside(t)) return t;
      if (clipped && inside(t + start.inMilliseconds)) {
        return t + start.inMilliseconds;
      }
    }
    return null;
  }

  /// Fills unknown times from neighbours and keeps cues in order.
  static List<Cue> repairTimes(List<({int? s, int? e, String t})> rows,
      int windowStart, int? windowEnd) {
    if (rows.isEmpty) return const [];
    final starts = rows.map((r) => r.s).toList();
    // Out-of-order starts are as wrong as missing ones.
    var last = -1;
    for (var i = 0; i < starts.length; i++) {
      final s = starts[i];
      if (s == null) continue;
      if (s < last) {
        starts[i] = null;
      } else {
        last = s;
      }
    }
    // Interpolate gaps between known starts.
    for (var i = 0; i < starts.length; i++) {
      if (starts[i] != null) continue;
      var j = i;
      while (j < starts.length && starts[j] == null) {
        j++;
      }
      final before = i == 0 ? windowStart : starts[i - 1]!;
      final after = j < starts.length
          ? starts[j]!
          : (windowEnd ?? before + (j - i + 1) * 3000);
      final step = (after - before) / (j - i + 1);
      for (var k = i; k < j; k++) {
        starts[k] = (before + step * (k - i + 1)).round();
      }
      i = j;
    }

    final out = <Cue>[];
    for (var i = 0; i < rows.length; i++) {
      final s = starts[i]!;
      final next = i + 1 < rows.length ? starts[i + 1]! : null;
      var e = rows[i].e;
      if (e == null || e <= s || (e - s) > 30000) {
        e = next != null && next > s ? next : s + 2500;
      }
      out.add(Cue(startMs: s, endMs: e, text: rows[i].t));
    }
    return out;
  }
}

/// Every plausible reading of a model timestamp, most likely first.
List<int> clockCandidates(Object? v) {
  final out = <int>[];
  final main = parseClock(v);
  if (main != null) out.add(main);
  if (v is String) {
    final p = v.trim().replaceAll(',', '.').split(':');
    if (p.length == 3) {
      // "00:16:36" meant as MM:SS:centiseconds or HH:MM:SS → also try MM:SS.cc
      final a = double.tryParse(p[0]),
          b = double.tryParse(p[1]),
          c = double.tryParse(p[2]);
      if (a != null && b != null && c != null) {
        out.add(((a * 60 + b + c / 100) * 1000).round());
        out.add(((a * 60 + b + c / 1000) * 1000).round());
      }
    }
  }
  return out;
}

/// "1:02:03.5" / "02:03,500" / "123.4" / 123 → milliseconds.
int? parseClock(Object? v) {
  if (v is num) return (v * 1000).round();
  if (v is! String) return null;
  final s = v.trim().replaceAll(',', '.');
  if (s.isEmpty) return null;
  final parts = s.split(':');
  try {
    var secs = 0.0;
    for (final p in parts) {
      secs = secs * 60 + double.parse(p);
    }
    return (secs * 1000).round();
  } catch (_) {
    return null;
  }
}

/// 75 minutes 3 seconds → "75:03".
String formatMinSec(Duration d) =>
    '${d.inMinutes}:${(d.inSeconds % 60).toString().padLeft(2, '0')}';

String videoMimeType(String path) {
  final ext = path.split('.').last.toLowerCase();
  return switch (ext) {
    'mov' => 'video/quicktime',
    'avi' => 'video/x-msvideo',
    'webm' => 'video/webm',
    'mkv' => 'video/x-matroska',
    'wmv' => 'video/x-ms-wmv',
    'flv' => 'video/x-flv',
    '3gp' => 'video/3gpp',
    'mpg' || 'mpeg' => 'video/mpeg',
    _ => 'video/mp4',
  };
}
