import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Tells the time. The app uses the clock of the phone, and tests a fixed time.
typedef Now = DateTime Function();

extension NowOfContext on BuildContext {
  /// The current time. Nothing is built again when it changes, but the main
  /// screen does that every minute.
  DateTime get now => read<Now>()();
}
