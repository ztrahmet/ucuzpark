import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ucuzpark/data/repositories/place_repository.dart';
import 'package:ucuzpark/domain/models/destination.dart';
import 'package:ucuzpark/l10n/l10n.dart';
import 'package:ucuzpark/presentation/app_routes.dart';
import 'package:ucuzpark/presentation/destination/current_location_cubit.dart';
import 'package:ucuzpark/presentation/destination/current_location_tile.dart';
import 'package:ucuzpark/presentation/destination/place_search_bloc.dart';
import 'package:ucuzpark/presentation/destination/recent_places.dart';
import 'package:ucuzpark/presentation/widgets/error_view.dart';
import 'package:ucuzpark/presentation/widgets/loading_view.dart';
import 'package:ucuzpark/presentation/widgets/message_view.dart';

/// Lets the user choose a [Destination] for the search page.
class DestinationPage extends StatelessWidget {
  const DestinationPage({this.choices = const SearchChoices(), super.key});

  final SearchChoices choices;

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (context) => PlaceSearchBloc(context.read())),
        BlocProvider(create: (context) => CurrentLocationCubit(context.read())),
      ],
      child: _DestinationView(choices),
    );
  }
}

class _DestinationView extends StatefulWidget {
  const _DestinationView(this.choices);

  final SearchChoices choices;

  @override
  State<_DestinationView> createState() => _DestinationViewState();
}

class _DestinationViewState extends State<_DestinationView> {
  final _textController = TextEditingController();

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  void _search() {
    context.read<CurrentLocationCubit>().cancel();
    context.read<PlaceSearchBloc>().add(
      PlaceSearchTextChanged(_textController.text),
    );
  }

  void _clear() {
    _textController.clear();
    _search();
  }

  void _chooseOnMap() {
    context.read<CurrentLocationCubit>().cancel();
    context.goTo(AppRoutes.destinationMap, widget.choices);
  }

  void _choosePlace(Place place) {
    unawaited(context.read<PlaceRepository>().remember(place));
    _choose(place);
  }

  void _choose(Destination destination) {
    context.goTo(
      AppRoutes.search,
      widget.choices.copyWith(destination: destination),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Scaffold(
      appBar: AppBar(
        title: TextField(
          controller: _textController,
          autofocus: true,
          textInputAction: TextInputAction.search,
          decoration: InputDecoration(
            hintText: l10n.destinationSearchHint,
            border: InputBorder.none,
          ),
          onChanged: (_) => _search(),
        ),
        actions: [
          IconButton(
            onPressed: _clear,
            tooltip: l10n.destinationClear,
            icon: const Icon(Icons.close),
          ),
        ],
      ),
      // Everything scrolls together, and scrolling hides the keyboard. In
      // landscape, there would be no room for the places otherwise.
      body: CustomScrollView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        slivers: [
          SliverList.list(
            children: [
              CurrentLocationTile(onFound: _choose),
              ListTile(
                leading: const Icon(Icons.map_outlined),
                title: Text(l10n.destinationChooseOnMap),
                onTap: _chooseOnMap,
              ),
              const Divider(height: 1),
            ],
          ),
          SliverSafeArea(
            top: false,
            sliver: BlocBuilder<PlaceSearchBloc, PlaceSearchState>(
              builder: (context, state) => switch (state) {
                PlaceSearchIdle() => SliverMainAxisGroup(
                  slivers: [
                    _Hint(l10n.destinationTypeMore),
                    RecentPlaces(onChosen: _choosePlace),
                  ],
                ),
                PlaceSearchLoading() => const _RestOfPage(LoadingView()),
                PlaceSearchLoaded(places: []) => _RestOfPage(
                  MessageView(
                    icon: Icons.search_off,
                    title: l10n.destinationNotFoundTitle,
                    body: l10n.destinationNotFoundBody,
                  ),
                ),
                PlaceSearchLoaded(:final places) => _PlaceList(
                  places,
                  onChosen: _choosePlace,
                ),
                PlaceSearchFailed(:final error) => _RestOfPage(
                  ErrorView(error: error, onRetry: _search),
                ),
              },
            ),
          ),
        ],
      ),
    );
  }
}

/// Centers [child] in the space that is left, or makes the page longer.
class _RestOfPage extends StatelessWidget {
  const _RestOfPage(this.child);

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return SliverFillRemaining(hasScrollBody: false, child: child);
  }
}

class _Hint extends StatelessWidget {
  const _Hint(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return SliverPadding(
      padding: const EdgeInsets.all(16),
      sliver: SliverToBoxAdapter(
        child: Text(text, style: Theme.of(context).textTheme.bodyMedium),
      ),
    );
  }
}

class _PlaceList extends StatelessWidget {
  const _PlaceList(this.places, {required this.onChosen});

  final List<Place> places;
  final ValueChanged<Place> onChosen;

  @override
  Widget build(BuildContext context) {
    return SliverList.list(
      children: [
        for (final place in places)
          ListTile(
            leading: const Icon(Icons.place_outlined),
            title: Text(place.name),
            subtitle: place.area.isEmpty ? null : Text(place.area),
            onTap: () => onChosen(place),
          ),
        Padding(
          padding: const EdgeInsets.all(16),
          child: Text(
            context.l10n.destinationAttribution,
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ),
      ],
    );
  }
}
