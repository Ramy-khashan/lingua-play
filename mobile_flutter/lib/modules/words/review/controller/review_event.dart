part of 'review_bloc.dart';

sealed class ReviewEvent extends Equatable {
  const ReviewEvent();

  @override
  List<Object> get props => [];
}

final class ReviewStarted extends ReviewEvent {
  const ReviewStarted();
}

/// Shows the meaning.
final class ReviewFlipped extends ReviewEvent {
  const ReviewFlipped();
}

final class ReviewGraded extends ReviewEvent {
  const ReviewGraded(this.grade);
  final ReviewGrade grade;

  @override
  List<Object> get props => [grade];
}
