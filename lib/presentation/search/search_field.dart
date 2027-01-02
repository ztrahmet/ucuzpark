import 'package:flutter/widgets.dart';
import 'package:ucuzpark/l10n/l10n.dart';
import 'package:ucuzpark/presentation/design/app_theme.dart';
import 'package:ucuzpark/presentation/design/buttons.dart';
import 'package:ucuzpark/presentation/search/search_pill.dart';
import 'package:ucuzpark/presentation/sheet/sheet_title.dart';

/// The text that the user searches for.
class const SearchField({
  required final ValueChanged<String> onChanged,
  required final VoidCallback onLeave,
  super.key,
}) extends StatefulWidget {
  @override
  State<SearchField> createState() => _SearchFieldState();
}

class _SearchFieldState extends State<SearchField>
    implements TextSelectionGestureDetectorBuilderDelegate {
  final _controller = TextEditingController();
  final _focus = FocusNode();

  late final _gestures = TextSelectionGestureDetectorBuilder(delegate: this);

  @override
  final editableTextKey = GlobalKey<EditableTextState>();

  @override
  bool get forcePressEnabled => false;

  @override
  bool get selectionEnabled => true;

  @override
  void dispose() {
    _controller.dispose();
    _focus.dispose();
    super.dispose();
  }

  /// Clears the text first, and leaves the page if there is none.
  void _close() {
    if (_controller.text.isEmpty) return widget.onLeave();
    _controller.clear();
    widget.onChanged('');
    _focus.requestFocus();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    return Padding(
      padding: const .symmetric(horizontal: SheetTitle.margin),
      child: ListenableBuilder(
        listenable: _controller,
        builder: (context, field) => SearchPill(
          isEmpty: _controller.text.isEmpty,
          button: IconTapButton(icon: .close, label: l10n.close, onTap: _close),
          field: field,
        ),
        child: Semantics(
          label: l10n.destinationWhere,
          child: _gestures.buildGestureDetector(
            behavior: .translucent,
            child: EditableText(
              key: editableTextKey,
              controller: _controller,
              focusNode: _focus,
              autofocus: true,
              style: AppText.title.copyWith(color: colors.ink),
              cursorColor: colors.ink,
              backgroundCursorColor: colors.muted,
              selectionColor: colors.accent.withValues(alpha: 0.5),
              rendererIgnoresPointer: true,
              textInputAction: .search,
              keyboardAppearance: colors.brightness,
              contextMenuBuilder: (context, state) => _EditMenu(state),
              onChanged: widget.onChanged,
            ),
          ),
        ),
      ),
    );
  }
}

/// Paste, copy and so on, above the selected text.
class const _EditMenu(final EditableTextState state) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final words = WidgetsLocalizations.of(context);
    final colors = context.colors;
    final anchors = state.contextMenuAnchors;
    final items = [
      for (final item in state.contextMenuButtonItems)
        if (switch (item.type) {
              .cut => words.cutButtonLabel,
              .copy => words.copyButtonLabel,
              .paste => words.pasteButtonLabel,
              .selectAll => words.selectAllButtonLabel,
              _ => null,
            }
            case final label?)
          (label: label, onTap: item.onPressed),
    ];

    return CustomSingleChildLayout(
      delegate: TextSelectionToolbarLayoutDelegate(
        anchorAbove: anchors.primaryAnchor - const Offset(0, 12),
        anchorBelow:
            (anchors.secondaryAnchor ?? anchors.primaryAnchor) +
            const Offset(0, 24),
      ),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: colors.ink,
          borderRadius: .circular(24),
        ),
        child: Padding(
          padding: const .symmetric(horizontal: 6),
          child: Row(
            mainAxisSize: .min,
            children: [
              for (final (:label, :onTap) in items)
                Tappable(
                  onTap: onTap,
                  child: Container(
                    constraints: const BoxConstraints(minHeight: 48),
                    alignment: .center,
                    padding: const .symmetric(horizontal: 12),
                    child: Text(
                      label,
                      style: AppText.label.copyWith(color: colors.surface),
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
