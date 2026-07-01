/// Reads values from a JSON object and throws a [FormatException] when a value
/// is missing or has the wrong type, so one kind of error covers all bad data.
extension JsonReader on Map<String, dynamic> {
  String readString(String key) => _read<String>(key).trim();

  /// Reads a text that may be missing. Returns '' in that case.
  String readOptionalString(String key) => (_read<String?>(key) ?? '').trim();

  int readInt(String key) => _read<num>(key).toInt();

  /// Reads a number that the API sends as text, such as "41.0246".
  double readDecimalText(String key) {
    final number = double.parse(_read<String>(key));
    if (!number.isFinite) throw FormatException('"$key" is not finite');
    return number;
  }

  T _read<T>(String key) {
    final value = this[key];
    if (value is T) return value;
    throw FormatException('Expected $T for "$key" but found $value');
  }
}
