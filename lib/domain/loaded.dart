/// Data together with the time when it was loaded from the internet.
typedef Loaded<T> = ({T data, DateTime loadedAt});

extension LoadingTime on DateTime {
  /// Whether something that was loaded at this time is younger than [lifetime].
  bool isRecent(Duration lifetime, {required DateTime now}) {
    final age = now.difference(this);
    // Negative after the clock of the phone was set back.
    return !age.isNegative && age < lifetime;
  }
}
