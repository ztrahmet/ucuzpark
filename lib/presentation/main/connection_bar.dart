import 'dart:math';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ucuzpark/domain/errors/api_exception.dart';
import 'package:ucuzpark/l10n/l10n.dart';
import 'package:ucuzpark/presentation/design/app_icon.dart';
import 'package:ucuzpark/presentation/design/app_motion.dart';
import 'package:ucuzpark/presentation/design/app_theme.dart';
import 'package:ucuzpark/presentation/design/buttons.dart';
import 'package:ucuzpark/presentation/format.dart';
import 'package:ucuzpark/presentation/now.dart';

/// Says at the top of every page that the data is not the latest, for as long
/// as that is so. The [child] moves down to make room.
class const ConnectionBar({
  required final bool isOnline,

  /// Why the visible data is not the latest. Null if it is.
  required final ApiException? error,

  /// When the visible data was loaded. Null if there is none.
  required final DateTime? dataFrom,

  required final VoidCallback onRetry,
  required final Widget child,
  super.key,
}) extends StatelessWidget {
  static const double _maxTextScale = 1.4;

  /// With the part behind the status bar. All of it can be tapped.
  static double heightOf(BuildContext context) {
    final text = MediaQuery.textScalerOf(context)
        .clamp(maxScaleFactor: _maxTextScale)
        .scale(20);
    return max(48, MediaQuery.viewPaddingOf(context).top + text + 12);
  }

  /// Null while everything is fine.
  String? _textIn(AppLocalizations l10n, {required DateTime now}) {
    final dataFrom = this.dataFrom;
    final age = dataFrom == null ? null : l10n.age(now.difference(dataFrom));
    if (!isOnline || error is NoConnectionException) {
      return age == null
          ? l10n.errorNoConnectionTitle
          : l10n.savedDataOffline(age);
    }
    if (error == null) return null;
    return age == null
        ? l10n.noDataServerError
        : l10n.savedDataServerError(age);
  }

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final text = _textIn(context.l10n, now: context.now);

    return TweenAnimationBuilder(
      tween: Tween<double>(
        end: text == null ? 0 : heightOf(context) - media.viewPadding.top,
      ),
      duration: AppMotion.pageIn(context),
      curve: Curves.easeInOut,
      builder: (context, room, child) {
        final taken = EdgeInsets.only(top: room);
        return Stack(
          children: [
            MediaQuery(
              data: media.copyWith(
                padding: media.padding + taken,
                viewPadding: media.viewPadding + taken,
              ),
              child: child!,
            ),
            if (text != null)
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                height: media.viewPadding.top + room,
                child: _Bar(text, onRetry: onRetry),
              ),
          ],
        );
      },
      child: child,
    );
  }
}

class const _Bar(final String text, {required final VoidCallback onRetry})
    extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final style = AppText.label.copyWith(fontSize: 15);

    return AnnotatedRegion(
      // The map below may have another theme.
      value: SystemUiOverlayStyle(
        statusBarBrightness: colors.brightness,
        statusBarIconBrightness: colors.opposite,
      ),
      child: Semantics(
        liveRegion: true,
        child: Tappable(
          onTap: onRetry,
          radius: 0,
          child: Container(
            alignment: .bottomCenter,
            padding: const .fromLTRB(16, 0, 16, 7),
            decoration: BoxDecoration(
              color: colors.raised,
              border: Border(bottom: BorderSide(color: colors.line)),
            ),
            child: MediaQuery.withClampedTextScaling(
              maxScaleFactor: ConnectionBar._maxTextScale,
              child: Row(
                mainAxisSize: .min,
                children: [
                  const AppIcon(AppIcons.offline, size: 17),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      text,
                      maxLines: 1,
                      overflow: .ellipsis,
                      style: style,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Text(
                    context.l10n.tryAgain,
                    style: style.copyWith(decoration: .underline),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
