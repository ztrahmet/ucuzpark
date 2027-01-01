import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ucuzpark/data/location/location_service.dart';
import 'package:ucuzpark/domain/errors/location_exception.dart';
import 'package:ucuzpark/domain/models/destination.dart';
import 'package:ucuzpark/l10n/l10n.dart';
import 'package:ucuzpark/presentation/destination/current_location_cubit.dart';

/// Finds the position of the phone.
class CurrentLocationTile extends StatelessWidget {
  const CurrentLocationTile({required this.onFound, super.key});

  final ValueChanged<CurrentLocation> onFound;

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<CurrentLocationCubit, CurrentLocationState>(
      listener: (context, state) => switch (state) {
        CurrentLocationFound(:final location) => onFound(location),
        CurrentLocationFailed(:final problem) => _explain(context, problem),
        CurrentLocationIdle() || CurrentLocationLoading() => null,
      },
      builder: (context, state) {
        final isLoading = state is CurrentLocationLoading;

        return ListTile(
          leading: isLoading
              ? SizedBox.square(
                  dimension: 24,
                  child: CircularProgressIndicator(
                    strokeWidth: 3,
                    semanticsLabel: context.l10n.loading,
                  ),
                )
              : const Icon(Icons.my_location),
          title: Text(context.l10n.destinationUseLocation),
          enabled: !isLoading,
          onTap: context.read<CurrentLocationCubit>().find,
        );
      },
    );
  }

  void _explain(BuildContext context, LocationProblem problem) {
    final l10n = context.l10n;
    final service = context.read<LocationService>();
    final (text, openSettings) = switch (problem) {
      LocationProblem.turnedOff => (
        l10n.locationTurnedOff,
        service.openLocationSettings,
      ),
      LocationProblem.denied => (l10n.locationDenied, null),
      LocationProblem.deniedForever => (
        l10n.locationDenied,
        service.openAppSettings,
      ),
      LocationProblem.notFound => (l10n.locationNotFound, null),
      LocationProblem.outsideIstanbul => (l10n.locationOutsideIstanbul, null),
    };

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(text),
          action: openSettings == null
              ? null
              : SnackBarAction(
                  label: l10n.locationSettings,
                  onPressed: openSettings,
                ),
        ),
      );
  }
}
