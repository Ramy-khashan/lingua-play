part of 'reader_bloc.dart';

sealed class ReaderEvent extends Equatable {
  const ReaderEvent();

  @override
  List<Object> get props => [];
}

final class ReaderStarted extends ReaderEvent {
  const ReaderStarted();
}

/// The first paragraph on screen.
final class ReaderPositionChanged extends ReaderEvent {
  const ReaderPositionChanged(this.index);
  final int index;

  @override
  List<Object> get props => [index];
}

final class ReaderReadAloudPressed extends ReaderEvent {
  const ReaderReadAloudPressed(this.index);
  final int index;

  @override
  List<Object> get props => [index];
}

final class ReaderStopPressed extends ReaderEvent {
  const ReaderStopPressed();
}

final class _ReaderWordsChanged extends ReaderEvent {
  const _ReaderWordsChanged();
}
