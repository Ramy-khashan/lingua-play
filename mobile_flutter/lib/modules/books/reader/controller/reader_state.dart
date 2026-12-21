part of 'reader_bloc.dart';

class ReaderState extends Equatable {
  const ReaderState({
    this.status = RequestStatus.init,
    this.error = '',
    this.paragraphs = const [],
    this.headings = const [],
    this.wordsBefore = const [],
    this.totalWords = 0,
    this.initialIndex = 0,
    this.visible = 0,
    this.speaking = -1,
    this.saved = const {},
  });

  final RequestStatus status;
  final String error;
  final List<String> paragraphs;

  /// Which paragraphs are chapter headings.
  final List<bool> headings;

  /// Words before each paragraph (for "time left").
  final List<int> wordsBefore;
  final int totalWords;

  /// Where the book opened.
  final int initialIndex;

  /// The first paragraph on screen.
  final int visible;

  /// The paragraph being read aloud, or -1.
  final int speaking;

  /// Lowercase words and lemmas the learner saved.
  final Set<String> saved;

  double get progress =>
      paragraphs.isEmpty ? 0 : (visible + 1) / paragraphs.length;

  /// Minutes left at [ReaderBloc.wordsPerMinute].
  int get minutesLeft {
    if (wordsBefore.isEmpty) return 0;
    final left = totalWords - wordsBefore[visible];
    return (left / ReaderBloc.wordsPerMinute).ceil();
  }

  ReaderState copyWith({
    RequestStatus? status,
    String? error,
    List<String>? paragraphs,
    List<bool>? headings,
    List<int>? wordsBefore,
    int? totalWords,
    int? initialIndex,
    int? visible,
    int? speaking,
    Set<String>? saved,
  }) =>
      ReaderState(
        status: status ?? this.status,
        error: error ?? this.error,
        paragraphs: paragraphs ?? this.paragraphs,
        headings: headings ?? this.headings,
        wordsBefore: wordsBefore ?? this.wordsBefore,
        totalWords: totalWords ?? this.totalWords,
        initialIndex: initialIndex ?? this.initialIndex,
        visible: visible ?? this.visible,
        speaking: speaking ?? this.speaking,
        saved: saved ?? this.saved,
      );

  // The text lists never change after loading: compare them by identity.
  @override
  List<Object> get props => [
        status,
        error,
        identityHashCode(paragraphs),
        totalWords,
        initialIndex,
        visible,
        speaking,
        identityHashCode(saved),
      ];
}
