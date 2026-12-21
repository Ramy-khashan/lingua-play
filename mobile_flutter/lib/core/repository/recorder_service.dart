import 'dart:io';
import 'dart:math' as math;

import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:record/record.dart';

/// Records the learner's singing to a small m4a file (AAC, mono, 32 kbps).
/// One take at a time; a new take overwrites the last one.
class RecorderService {
  AudioRecorder? _rec;
  String? _path;

  AudioRecorder get _r => _rec ??= AudioRecorder();

  Future<bool> hasPermission() => _r.hasPermission();

  /// The learner said "don't ask again": only the phone's settings help.
  Future<bool> isPermanentlyDenied() =>
      Permission.microphone.isPermanentlyDenied;

  Future<bool> openSettings() => openAppSettings();

  Future<void> start() async {
    final dir = await getTemporaryDirectory();
    _path = '${dir.path}/song_take.m4a';
    final old = File(_path!);
    if (await old.exists()) await old.delete();
    await _r.start(
      const RecordConfig(
        encoder: AudioEncoder.aacLc,
        numChannels: 1,
        bitRate: 32000,
        sampleRate: 44100,
        // The karaoke video plays at the same time: keep recording.
        audioInterruption: AudioInterruptionMode.none,
      ),
      path: _path!,
    );
  }

  Future<void> pause() => _r.pause();
  Future<void> resume() => _r.resume();

  /// The finished take, or null when nothing was recorded.
  Future<File?> stop() async {
    final path = await _r.stop() ?? _path;
    if (path == null) return null;
    final f = File(path);
    return await f.exists() ? f : null;
  }

  /// Stops and deletes the take.
  Future<void> cancel() async {
    if (_rec != null) await _r.cancel();
    final p = _path;
    if (p != null && await File(p).exists()) await File(p).delete();
  }

  /// Loudness 0..1 for a small meter.
  Stream<double> get level => _r
      .onAmplitudeChanged(const Duration(milliseconds: 120))
      .map((a) => math.pow(10, a.current.clamp(-60.0, 0.0) / 40).toDouble())
      .map((v) => ((v - 0.03) / 0.97).clamp(0.0, 1.0));

  Future<void> dispose() async {
    await _rec?.dispose();
    _rec = null;
  }
}
