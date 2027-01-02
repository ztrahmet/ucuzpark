import 'package:equatable/equatable.dart';

enum ThemeChoice { phone, light, dark }

/// The map has the theme of the app, or always the same.
enum MapThemeChoice { app, light, dark }

/// What the user has chosen once for the whole app.
class const Settings({
  /// The stay of a new search.
  final Duration usualStay = const Duration(hours: 2),

  /// Whether the user goes on by public transport, so that half prices count.
  final bool usesParkAndRide = false,

  final ThemeChoice theme = .phone,
  final MapThemeChoice mapTheme = .app,

  /// A language code such as "tr", or null for the language of the phone.
  final String? language,
}) extends Equatable {
  /// The [language] is a function, because null is one of its values.
  Settings copyWith({
    Duration? usualStay,
    bool? usesParkAndRide,
    ThemeChoice? theme,
    MapThemeChoice? mapTheme,
    String? Function()? language,
  }) {
    return Settings(
      usualStay: usualStay ?? this.usualStay,
      usesParkAndRide: usesParkAndRide ?? this.usesParkAndRide,
      theme: theme ?? this.theme,
      mapTheme: mapTheme ?? this.mapTheme,
      language: language == null ? this.language : language(),
    );
  }

  @override
  List<Object?> get props => [
    usualStay,
    usesParkAndRide,
    theme,
    mapTheme,
    language,
  ];
}
