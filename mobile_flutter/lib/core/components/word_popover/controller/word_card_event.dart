part of 'word_card_bloc.dart';

sealed class WordCardEvent extends Equatable {
  const WordCardEvent();

  @override
  List<Object> get props => [];
}

final class WordCardStarted extends WordCardEvent {
  const WordCardStarted();
}

final class _WordCardQuickArrived extends WordCardEvent {
  const _WordCardQuickArrived(this.meaning);
  final String meaning;

  @override
  List<Object> get props => [meaning];
}

final class WordCardSavePressed extends WordCardEvent {
  const WordCardSavePressed();
}

final class WordCardNoticeConsumed extends WordCardEvent {
  const WordCardNoticeConsumed();
}
