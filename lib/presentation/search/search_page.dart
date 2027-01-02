import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ucuzpark/domain/models/destination.dart';
import 'package:ucuzpark/l10n/l10n.dart';
import 'package:ucuzpark/presentation/design/app_icon.dart';
import 'package:ucuzpark/presentation/design/app_theme.dart';
import 'package:ucuzpark/presentation/design/buttons.dart';
import 'package:ucuzpark/presentation/design/loading.dart';
import 'package:ucuzpark/presentation/design/message_view.dart';
import 'package:ucuzpark/presentation/design/texts.dart';
import 'package:ucuzpark/presentation/errors/error_message.dart';
import 'package:ucuzpark/presentation/search/place_search_cubit.dart';
import 'package:ucuzpark/presentation/search/search_field.dart';
import 'package:ucuzpark/presentation/sheet/sheet_content.dart';

/// Finds a destination by its name.
class const SearchPage({
  /// The places that were chosen before, the latest first.
  required final List<Place> recent,

  required final bool isLocating,
  required final VoidCallback onNearMe,

  /// The user wants to tap the destination on the map.
  required final VoidCallback onTapMap,

  required final ValueChanged<Place> onChosen,
  required final ValueChanged<Place> onForget,
  required final VoidCallback onLeave,
  super.key,
}) extends StatefulWidget {
  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  late final _search = PlaceSearchCubit(context.read());

  String _text = '';

  @override
  void dispose() {
    _search.close().ignore();
    super.dispose();
  }

  void _find(String text) {
    _text = text;
    _search.find(text).ignore();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return SheetContent(
      title: l10n.destinationWhere,
      size: .full,
      header: Padding(
        padding: const .only(bottom: 12),
        child: SearchField(onChanged: _find, onLeave: widget.onLeave),
      ),
      slivers: [
        BlocBuilder<PlaceSearchCubit, PlaceSearchState>(
          bloc: _search,
          builder: (context, state) => switch (state) {
            PlaceSearchIdle() => _buildStart(context),
            PlaceSearchLoading() => const SliverToBoxAdapter(
              child: Padding(
                padding: .all(32),
                child: Center(child: Spinner(size: 32)),
              ),
            ),
            PlaceSearchLoaded(places: []) => SliverToBoxAdapter(
              child: MessageView(
                icon: .search,
                title: l10n.destinationNotFoundTitle,
                body: l10n.destinationNotFoundBody,
              ),
            ),
            PlaceSearchLoaded(:final places) => SliverList.list(
              children: [
                for (final place in places)
                  _Row(
                    icon: .place,
                    title: place.name,
                    details: place.area,
                    onTap: () => widget.onChosen(place),
                  ),
                _Note(l10n.destinationCredit),
              ],
            ),
            PlaceSearchFailed(:final error) => SliverToBoxAdapter(
              child: ErrorMessage(error, onRetry: () => _find(_text)),
            ),
          },
        ),
      ],
    );
  }

  Widget _buildStart(BuildContext context) {
    final l10n = context.l10n;

    return SliverList.list(
      children: [
        _Row(
          icon: .location,
          title: l10n.destinationNearMe,
          isLoading: widget.isLocating,
          onTap: widget.isLocating ? null : widget.onNearMe,
        ),
        _Row(
          icon: .place,
          title: l10n.destinationTapMap,
          onTap: widget.onTapMap,
        ),
        for (final place in widget.recent)
          _Row(
            key: ValueKey(place),
            icon: .clock,
            title: place.name,
            details: place.area,
            onTap: () => widget.onChosen(place),
            onForget: () => widget.onForget(place),
          ),
        _Note(l10n.destinationTypeMore),
      ],
    );
  }
}

class const _Row({
  required final AppIcons icon,
  required final String title,
  required final VoidCallback? onTap,

  /// May be empty.
  final String details = '',

  final bool isLoading = false,
  final VoidCallback? onForget,
  super.key,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final onForget = this.onForget;

    return Row(
      children: [
        Expanded(
          child: Tappable(
            onTap: onTap,
            radius: 20,
            child: Container(
              constraints: const BoxConstraints(minHeight: 62),
              padding: const .symmetric(vertical: 8, horizontal: 4),
              child: Row(
                children: [
                  Container(
                    width: 42,
                    height: 42,
                    alignment: .center,
                    decoration: BoxDecoration(
                      color: colors.raised,
                      shape: .circle,
                    ),
                    child: isLoading ? const Spinner() : AppIcon(icon),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: TitleWithDetails(title: title, details: details),
                  ),
                ],
              ),
            ),
          ),
        ),
        if (onForget != null)
          IconTapButton(
            icon: .close,
            label: context.l10n.destinationForget(title),
            onTap: onForget,
          ),
      ],
    );
  }
}

class const _Note(final String text) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Padding(padding: const .all(8), child: SmallText(text));
  }
}
