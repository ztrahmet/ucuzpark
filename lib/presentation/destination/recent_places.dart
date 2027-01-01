import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ucuzpark/data/repositories/place_repository.dart';
import 'package:ucuzpark/domain/models/destination.dart';
import 'package:ucuzpark/l10n/l10n.dart';
import 'package:ucuzpark/presentation/widgets/section.dart';

/// The places the user has chosen before, as a sliver. Empty if there are none.
class RecentPlaces extends StatefulWidget {
  const RecentPlaces({required this.onChosen, super.key});

  final ValueChanged<Place> onChosen;

  @override
  State<RecentPlaces> createState() => _RecentPlacesState();
}

class _RecentPlacesState extends State<RecentPlaces> {
  late final PlaceRepository _repository = context.read();

  // Kept, because every call starts a new query.
  late final Stream<List<Place>> _places = _repository.watchRecent();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return StreamBuilder(
      stream: _places,
      builder: (context, snapshot) {
        final places = snapshot.data ?? const [];
        if (places.isEmpty) return const SliverToBoxAdapter();

        return SliverList.list(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 8, 0),
              child: Row(
                children: [
                  Expanded(child: SectionTitle(l10n.destinationRecent)),
                  TextButton(
                    onPressed: _repository.forgetAll,
                    child: Text(l10n.destinationForgetAll),
                  ),
                ],
              ),
            ),
            for (final place in places)
              ListTile(
                key: ValueKey(place),
                leading: const Icon(Icons.history),
                title: Text(place.name),
                subtitle: place.area.isEmpty ? null : Text(place.area),
                trailing: IconButton(
                  onPressed: () => _repository.forget(place),
                  tooltip: l10n.destinationForget(place.name),
                  icon: const Icon(Icons.close),
                ),
                onTap: () => widget.onChosen(place),
              ),
          ],
        );
      },
    );
  }
}
