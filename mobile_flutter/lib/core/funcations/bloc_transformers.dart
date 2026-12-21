import 'package:flutter_bloc/flutter_bloc.dart';

/// Handles one event at a time, in order (each waits for the one before).
EventTransformer<E> sequential<E>() =>
    (events, mapper) => events.asyncExpand(mapper);
