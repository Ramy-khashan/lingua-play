import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:lingua_play/core/components/player/player_adapter.dart';
import 'package:lingua_play/core/constants/app_enum.dart';
import 'package:lingua_play/core/constants/languages.dart';
import 'package:lingua_play/core/funcations/preference_utils.dart';
import 'package:lingua_play/core/repository/activity_repository.dart';
import 'package:lingua_play/core/repository/ai_tutor.dart';
import 'package:lingua_play/core/repository/data_bus.dart';
import 'package:lingua_play/core/repository/models/models.dart';
import 'package:lingua_play/core/repository/repository.dart';
import 'package:lingua_play/core/repository/settings_repository.dart';
import 'package:lingua_play/modules/videos/player/controller/player_bloc.dart';

const _cues = [
  Cue(startMs: 0, endMs: 2000, text: 'Hello there.'),
  Cue(startMs: 2000, endMs: 4000, text: 'How are you?'),
  Cue(startMs: 4000, endMs: 6000, text: 'Fine, thanks.'),
];

class _FakePlayer extends PlayerAdapter {
  final ctrl = StreamController<Duration>();
  final calls = <String>[];
  bool playing = true;

  @override
  Stream<Duration> get positions => ctrl.stream;
  @override
  Future<void> init() async {}
  @override
  Future<void> play() async {
    playing = true;
    calls.add('play');
  }

  @override
  Future<void> pause() async {
    playing = false;
    calls.add('pause');
  }

  @override
  Future<void> seek(Duration d) async => calls.add('seek ${d.inMilliseconds}');
  @override
  Future<void> setRate(double r) async => calls.add('rate $r');
  @override
  bool get isPlaying => playing;
  @override
  Widget view() => const SizedBox();
  @override
  void dispose() => ctrl.close();
}

class _FakeRepo implements Repository {
  final saved = <int>[];

  @override
  Future<VideoItem> getVideo(String id) async => VideoItem(
      id: id,
      ownerId: 'me',
      lang: 'en',
      source: VideoSource.youtube,
      title: 'Test',
      youtubeId: 'abc',
      durationSec: 6,
      cues: _cues);

  @override
  Future<Map<String, VideoProgress>> videoProgress() async => const {};

  @override
  Future<void> saveVideoProgress(String videoId, int positionMs,
      {bool completed = false}) async {
    saved.add(positionMs);
  }

  @override
  Future<List<SavedWord>> listWords(String lang) async => const [];

  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

class _FakeTutor implements AiTutor {
  @override
  Future<String> translate(String text, LearningLanguage lang) async =>
      'T:$text';

  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

void main() {
  late SettingsRepository settings;
  late _FakeRepo repo;
  late _FakePlayer player;
  late PlayerBloc bloc;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await PreferenceUtils.init();
    settings = SettingsRepository(PreferenceUtils());
    repo = _FakeRepo();
    player = _FakePlayer();
    final bus = DataBus();
    bloc = PlayerBloc(
        'v1', repo, ActivityRepository(repo, bus), _FakeTutor(), settings, bus,
        adapterFor: (_, __) => player)
      ..add(const PlayerStarted());
    await bloc.stream.firstWhere((s) => s.status == RequestStatus.success);
  });

  tearDown(() => bloc.close());

  Future<void> tick(int ms) async {
    player.ctrl.add(Duration(milliseconds: ms));
    await Future<void>.delayed(Duration.zero);
  }

  test('follows the sentence being spoken', () async {
    await tick(500);
    expect(bloc.state.current, 0);
    await tick(2500);
    expect(bloc.state.current, 1);
  });

  test('loop seeks back at the end of the sentence', () async {
    if (bloc.state.autoPause) bloc.add(const PlayerAutoPauseToggled());
    await tick(2500);
    bloc.add(const PlayerLoopToggled());
    await Future<void>.delayed(Duration.zero);
    expect(bloc.state.loop, 1);
    player.calls.clear();
    await tick(4100);
    expect(player.calls, contains('seek 2000'));
  });

  test('auto-pause stops once after each sentence', () async {
    if (!bloc.state.autoPause) bloc.add(const PlayerAutoPauseToggled());
    await tick(500);
    player.calls.clear();
    await tick(2050);
    await tick(2100);
    expect(player.calls.where((c) => c == 'pause'), hasLength(1));
  });

  test('seek jumps to a sentence and plays', () async {
    bloc.add(const PlayerCueSought(2));
    await Future<void>.delayed(Duration.zero);
    expect(bloc.state.current, 2);
    expect(player.calls, containsAllInOrder(['seek 4000', 'play']));
    bloc.add(const PlayerCueSought(9)); // out of range: ignored
    await Future<void>.delayed(Duration.zero);
    expect(bloc.state.current, 2);
  });

  test('rate cycles through the speeds', () async {
    expect(bloc.state.rate, 1.0);
    bloc.add(const PlayerRateCycled());
    await Future<void>.delayed(Duration.zero);
    expect(bloc.state.rate, 1.25);
    bloc.add(const PlayerRateCycled());
    await Future<void>.delayed(Duration.zero);
    expect(bloc.state.rate, 0.5);
  });

  test('translations load once', () async {
    bloc.add(const PlayerTranslationNeeded(1));
    final s = await bloc.stream
        .firstWhere((s) => (s.translations[1] ?? '').isNotEmpty);
    expect(s.translations[1], 'T:How are you?');
  });

  test('in "both" mode the next line is translated ahead', () async {
    bloc.add(const PlayerModeChanged(SubtitleMode.targetAndArabic));
    await tick(500);
    await Future<void>.delayed(const Duration(milliseconds: 20));
    expect(bloc.state.current, 0);
    expect(bloc.state.translations[1], 'T:How are you?');
  });

  test('hiding subtitles forgets revealed lines', () async {
    bloc.add(const PlayerRevealed(0));
    await Future<void>.delayed(Duration.zero);
    expect(bloc.state.revealed, {0});
    bloc.add(const PlayerModeChanged(SubtitleMode.hidden));
    await Future<void>.delayed(Duration.zero);
    expect(bloc.state.revealed, isEmpty);
    expect(settings.current.subtitleMode, SubtitleMode.hidden);
  });

  test('closing saves where the learner stopped', () async {
    await tick(3000);
    await bloc.close();
    await Future<void>.delayed(Duration.zero);
    expect(repo.saved.last, 3000);
  });
}
