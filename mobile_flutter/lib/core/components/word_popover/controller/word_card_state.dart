part of 'word_card_bloc.dart';

/// A one-time message after saving.
enum WordNotice { none, saved, already, failed }

class WordCardState extends Equatable {
  const WordCardState({
    this.status = RequestStatus.init,
    this.quick = '',
    this.entry,
    this.error = '',
    this.saving = false,
    this.saved = false,
    this.notice = WordNotice.none,
  });

  final RequestStatus status;

  /// Instant on-device meaning, shown while the AI works.
  final String quick;
  final WordEntry? entry;
  final String error;
  final bool saving;
  final bool saved;
  final WordNotice notice;

  WordCardState copyWith({
    RequestStatus? status,
    String? quick,
    WordEntry? entry,
    String? error,
    bool? saving,
    bool? saved,
    WordNotice? notice,
  }) =>
      WordCardState(
        status: status ?? this.status,
        quick: quick ?? this.quick,
        entry: entry ?? this.entry,
        error: error ?? this.error,
        saving: saving ?? this.saving,
        saved: saved ?? this.saved,
        notice: notice ?? this.notice,
      );

  @override
  List<Object?> get props =>
      [status, quick, entry, error, saving, saved, notice];
}
