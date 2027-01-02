import 'package:flutter/widgets.dart';
import 'package:ucuzpark/l10n/l10n.dart';
import 'package:ucuzpark/presentation/design/app_theme.dart';
import 'package:ucuzpark/presentation/design/buttons.dart';

/// The top of a page in the sheet: its name, and the buttons to leave it if it
/// has any.
class const SheetTitle(
  final String text, {

  /// Whether the content starts with something that belongs to [text], and is
  /// close to it.
  final bool hasDetails = false,

  /// Leads to the page below.
  final VoidCallback? onBack,

  /// Leads to the map.
  final VoidCallback? onClose,

  super.key,
}) extends StatelessWidget {
  /// Around the content of a page. The buttons are this far from the top and
  /// the side.
  static const double margin = 16;

  /// How round the sheet is. Its corners go around the buttons evenly.
  static const double corner = margin + IconTapButton.circle / 2;

  /// What can be tapped of a button around its circle.
  static const double _around = (IconTapButton.size - IconTapButton.circle) / 2;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final (onBack, onClose) = (this.onBack, this.onClose);

    return Padding(
      padding: .fromLTRB(
        onBack == null ? margin : margin - _around,
        margin - _around,
        onClose == null ? margin : margin - _around,
        hasDetails ? 0 : margin - _around,
      ),
      child: Row(
        // Next to the first line of a long name.
        crossAxisAlignment: .start,
        spacing: 8,
        children: [
          if (onBack != null)
            IconTapButton(
              icon: .back,
              label: l10n.back,
              isRaised: true,
              onTap: onBack,
            ),
          Expanded(
            child: Container(
              constraints: const BoxConstraints(minHeight: IconTapButton.size),
              padding: const .symmetric(vertical: 9),
              alignment: .centerLeft,
              child: Semantics(
                header: true,
                child: Text(text, style: AppText.heading),
              ),
            ),
          ),
          if (onClose != null)
            IconTapButton(
              icon: .close,
              label: l10n.close,
              isRaised: true,
              onTap: onClose,
            ),
        ],
      ),
    );
  }
}
