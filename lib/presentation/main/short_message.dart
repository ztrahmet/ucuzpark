import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:ucuzpark/presentation/design/app_theme.dart';
import 'package:ucuzpark/presentation/design/buttons.dart';
import 'package:ucuzpark/presentation/main/top_bar.dart';
import 'package:ucuzpark/presentation/sheet/sheet_room.dart';

/// A message, and what a tap on it does.
typedef ShortMessage = ({String text, String? action, VoidCallback? onTap});

/// The message that is visible now. Each one goes away after a few seconds.
class ShortMessages extends ValueNotifier<ShortMessage?> {
  new() : super(null);

  Timer? _hiding;

  void show(String text, {String? action, VoidCallback? onTap}) {
    _hiding?.cancel();
    _hiding = Timer(const Duration(seconds: 5), hide);
    value = (text: text, action: action, onTap: onTap);
  }

  void hide() {
    _hiding?.cancel();
    value = null;
  }

  @override
  void dispose() {
    _hiding?.cancel();
    super.dispose();
  }
}

/// Shows the [messages] above all pages.
class const ShortMessageView(final ShortMessages messages, {super.key})
    extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: messages,
      builder: (context, message, _) =>
          message == null ? const SizedBox.shrink() : _Message(message),
    );
  }
}

class const _Message(final ShortMessage message) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final style = AppText.label.copyWith(fontSize: 15, color: colors.surface);
    final (:text, :action, :onTap) = message;
    final content = Container(
      constraints: const BoxConstraints(minHeight: 48),
      padding: const .symmetric(horizontal: 18, vertical: 8),
      decoration: BoxDecoration(color: colors.ink, borderRadius: .circular(24)),
      child: Row(
        mainAxisSize: .min,
        spacing: 14,
        children: [
          Flexible(child: Text(text, style: style)),
          if (action != null)
            Text(
              action,
              style: style.copyWith(
                decoration: .underline,
                decorationColor: colors.surface,
              ),
            ),
        ],
      ),
    );

    return Padding(
      // Below the buttons, and beside the sheet if that is beside the map.
      padding: .fromLTRB(
        SheetRoom.of(context).covered(0).left + 16,
        MediaQuery.viewPaddingOf(context).top + TopBar.height,
        16,
        0,
      ),
      child: Align(
        alignment: .topCenter,
        child: Semantics(
          liveRegion: true,
          child: onTap == null
              ? content
              : Tappable(onTap: onTap, radius: 24, child: content),
        ),
      ),
    );
  }
}
