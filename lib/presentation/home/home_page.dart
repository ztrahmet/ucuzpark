import 'package:flutter/widgets.dart';
import 'package:ucuzpark/domain/models/destination.dart';
import 'package:ucuzpark/l10n/l10n.dart';
import 'package:ucuzpark/presentation/design/app_icon.dart';
import 'package:ucuzpark/presentation/design/app_theme.dart';
import 'package:ucuzpark/presentation/design/buttons.dart';
import 'package:ucuzpark/presentation/design/loading.dart';
import 'package:ucuzpark/presentation/search/search_pill.dart';
import 'package:ucuzpark/presentation/sheet/sheet_content.dart';
import 'package:ucuzpark/presentation/sheet/sheet_title.dart';

/// The start: where does the user want to go?
class const HomePage({
  /// The places that were chosen before, the latest first.
  required final List<Place> recent,

  required final bool isLocating,
  required final VoidCallback onSearch,
  required final VoidCallback onNearMe,
  required final ValueChanged<Place> onChosen,
  super.key,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return SheetContent(
      title: l10n.appTitle,
      size: .header,
      onPulledUp: onSearch,
      header: Column(
        crossAxisAlignment: .stretch,
        children: [
          Padding(
            padding: const .symmetric(horizontal: SheetTitle.margin),
            child: Tappable(
              onTap: onSearch,
              radius: SearchPill.radius,
              child: const SearchPill(),
            ),
          ),
          const SizedBox(height: 12),
          SingleChildScrollView(
            scrollDirection: .horizontal,
            padding: const .fromLTRB(
              SheetTitle.margin,
              0,
              SheetTitle.margin,
              16,
            ),
            child: Row(
              spacing: 8,
              children: [
                _Chip(
                  text: l10n.destinationNearMe,
                  isMain: true,
                  isLoading: isLocating,
                  onTap: isLocating ? null : onNearMe,
                ),
                for (final place in recent)
                  _Chip(text: place.name, onTap: () => onChosen(place)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class const _Chip({
  required final String text,
  required final VoidCallback? onTap,
  final bool isMain = false,
  final bool isLoading = false,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final ink = isMain ? colors.onAccent : colors.ink;

    return Tappable(
      onTap: onTap,
      radius: 24,
      child: DefaultTextStyle.merge(
        style: TextStyle(color: ink),
        child: Container(
          constraints: const BoxConstraints(minHeight: 48, maxWidth: 220),
          padding: const .symmetric(horizontal: 16, vertical: 4),
          decoration: BoxDecoration(
            color: isMain ? colors.accent : null,
            border: isMain ? null : Border.all(color: colors.line, width: 1.5),
            borderRadius: .circular(24),
          ),
          child: Row(
            mainAxisSize: .min,
            children: [
              if (isLoading)
                const Spinner(size: 18)
              else if (isMain)
                const AppIcon(AppIcons.location, size: 18),
              if (isMain) const SizedBox(width: 8),
              Flexible(
                child: Text(
                  text,
                  maxLines: 1,
                  overflow: .ellipsis,
                  style: AppText.label.copyWith(
                    fontWeight: isMain ? FontWeight.w700 : null,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
