import 'package:google_mlkit_translation/google_mlkit_translation.dart';

/// Instant, offline word translation on the phone (Google ML Kit).
///
/// The AI gives the real meaning-in-context, but takes seconds; this shows
/// a first meaning immediately. Each language model (~30 MB) is downloaded
/// once in the background by [prepare].
class QuickTranslator {
  final _manager = OnDeviceTranslatorModelManager();
  final _translators = <String, OnDeviceTranslator>{};
  final _downloaded = <String>{};
  final _downloading = <String, Future<bool>>{};

  static TranslateLanguage? _lang(String code) =>
      TranslateLanguage.values.where((l) => l.bcpCode == code).firstOrNull;

  Future<bool> _ensure(String code) {
    if (_downloaded.contains(code)) return Future.value(true);
    return _downloading[code] ??= () async {
      try {
        var ok = await _manager.isModelDownloaded(code);
        if (!ok) ok = await _manager.downloadModel(code, isWifiRequired: false);
        if (ok) _downloaded.add(code);
        return ok;
      } catch (_) {
        return false;
      } finally {
        _downloading.remove(code);
      }
    }();
  }

  /// Starts downloading what [from] → [to] needs (safe to call often).
  void prepare(String from, String to) {
    if (from == to || _lang(from) == null || _lang(to) == null) return;
    _ensure(from);
    _ensure(to);
  }

  /// Null when the models aren't on the phone yet (or the pair isn't supported).
  Future<String?> translate(String text, String from, String to) async {
    final s = _lang(from), t = _lang(to);
    if (s == null || t == null || from == to) return null;
    if (!_downloaded.contains(from) || !_downloaded.contains(to)) {
      prepare(from, to);
      // Already on disk from an earlier session? Checking is quick.
      final ready =
          await Future.wait([_ensureIfPresent(from), _ensureIfPresent(to)]);
      if (ready.contains(false)) return null;
    }
    try {
      final tr = _translators.putIfAbsent('$from>$to',
          () => OnDeviceTranslator(sourceLanguage: s, targetLanguage: t));
      final out = (await tr.translateText(text)).trim();
      return out.isEmpty ? null : out;
    } catch (_) {
      return null;
    }
  }

  Future<bool> _ensureIfPresent(String code) async {
    if (_downloaded.contains(code)) return true;
    try {
      final ok = await _manager.isModelDownloaded(code);
      if (ok) _downloaded.add(code);
      return ok;
    } catch (_) {
      return false;
    }
  }
}
