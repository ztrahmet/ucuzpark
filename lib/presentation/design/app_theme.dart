import 'package:flutter/widgets.dart';

/// The colors of the app. Each has one meaning:
///
/// - [accent] is the best or the chosen one,
/// - [warning] is a problem at a car park the user could still choose,
/// - [location] is where the phone is.
///
/// Everything else is black, white and grey.
enum AppColors({
  required final Brightness brightness,
  required final Color surface,

  /// The background of boxes and controls on a [surface].
  required final Color raised,

  /// Text and icons. Also the background of the most important button.
  required final Color ink,

  /// Less important text. It is still easy to read on [surface] and [raised].
  required final Color muted,
  required final Color line,
  required final Color warning,
  required final Color location,

  /// The land on the map, which is also behind the app while it starts.
  required final Color map,
}) {
  light(
    brightness: .light,
    surface: Color(0xFFFFFFFF),
    raised: Color(0xFFF2F2F0),
    ink: Color(0xFF0C0C0C),
    muted: Color(0xFF646462),
    line: Color(0xFFDEDEDA),
    warning: Color(0xFFC6281C),
    location: Color(0xFF1467F0),
    map: Color(0xFFF5F4F0),
  ),
  dark(
    brightness: .dark,
    surface: Color(0xFF141414),
    raised: Color(0xFF222221),
    ink: Color(0xFFF6F6F4),
    muted: Color(0xFFA6A6A3),
    line: Color(0xFF363634),
    warning: Color(0xFFFF8474),
    location: Color(0xFF4B9BFF),
    map: Color(0xFF1A1C1F),
  );

  /// That of icons which are easy to see on these colors.
  Brightness get opposite =>
      brightness == .dark ? Brightness.light : Brightness.dark;

  Color get accent => const Color(0xFFBE8D00);

  /// Text and icons on the [accent]. Text must be bold and not small there, see
  /// [AppText.onAccent].
  Color get onAccent => const Color(0xFFFFFFFF);
}

/// The text styles of the app, without a color.
abstract final class AppText {
  static const _numbers = [FontFeature.tabularFigures()];

  static const body = TextStyle(
    fontFamily: 'Onest',
    fontSize: 16,
    height: 1.35,
    fontWeight: .w400,
    decoration: .none,
  );
  static final TextStyle small = body.copyWith(fontSize: 14);
  static final TextStyle label = body.copyWith(fontWeight: .w600, height: 1.25);

  /// The smallest text on the accent color that is still easy to read.
  static final TextStyle onAccent = label.copyWith(
    fontSize: 15,
    fontWeight: .w700,
  );
  static final TextStyle title = body.copyWith(
    fontSize: 21,
    height: 1.2,
    fontWeight: .w700,
    letterSpacing: -0.4,
  );
  static final TextStyle heading = title.copyWith(fontSize: 24, height: 1.25);
  static final TextStyle time = title.copyWith(
    fontSize: 22,
    fontFeatures: _numbers,
  );

  /// A price, in the size that fits its place.
  static TextStyle price(double size) => body.copyWith(
    fontSize: size,
    height: 1,
    fontWeight: .w700,
    letterSpacing: -size * 0.03,
    fontFeatures: _numbers,
  );
}

/// Gives the widgets below it the colors of the chosen theme.
class AppTheme extends InheritedWidget {
  new({required this.colors, required Widget child, super.key})
    : super(
        child: DefaultTextStyle(
          style: AppText.body.copyWith(color: colors.ink),
          child: child,
        ),
      );

  final AppColors colors;

  static AppColors of(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<AppTheme>()!.colors;
  }

  @override
  bool updateShouldNotify(AppTheme oldWidget) => colors != oldWidget.colors;
}

extension AppThemeOfContext on BuildContext {
  AppColors get colors => AppTheme.of(this);
}
