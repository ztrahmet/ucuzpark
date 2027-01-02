import 'package:flutter/widgets.dart';
import 'package:ucuzpark/domain/models/destination.dart';
import 'package:ucuzpark/domain/models/geo_point.dart';
import 'package:ucuzpark/l10n/l10n.dart';
import 'package:ucuzpark/presentation/design/app_theme.dart';
import 'package:ucuzpark/presentation/format.dart';
import 'package:ucuzpark/presentation/map/destination_pin.dart';
import 'package:ucuzpark/presentation/map/map_canvas.dart';
import 'package:ucuzpark/presentation/map/map_focus.dart';
import 'package:ucuzpark/presentation/map/map_layout.dart';
import 'package:ucuzpark/presentation/map/map_painter.dart';
import 'package:ucuzpark/presentation/map/price_label.dart';
import 'package:ucuzpark/presentation/map/radius_handle.dart';

/// The map with everything the app draws on it.
class const ParkingMap({
  required final MapCanvas canvas,

  /// The part of the map below the sheet and the buttons.
  required final EdgeInsets covered,

  required final ParkingMapContent content,
  required final ValueChanged<int> onCarPark,

  /// The user tapped the map where there is no car park.
  required final ValueChanged<GeoPoint> onPlace,

  required final ValueChanged<GeoPoint> onDestinationMoved,
  required final ValueChanged<int> onRadiusChanged,
  super.key,
}) extends StatefulWidget {
  @override
  State<ParkingMap> createState() => _ParkingMapState();
}

class _ParkingMapState extends State<ParkingMap> {
  /// How far a finger may miss a car park.
  static const double _reach = 24;

  MapFocus? _focus;
  MapPositions? _positions;
  MapLayout? _layout;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _updateFocus();
  }

  @override
  void didUpdateWidget(ParkingMap oldWidget) {
    super.didUpdateWidget(oldWidget);
    _updateFocus();
  }

  void _updateFocus() {
    final visible = widget.covered.deflateRect(
      Offset.zero & MediaQuery.sizeOf(context),
    );
    (_focus ??= MapFocus(
      widget.content,
      visible,
    )).update(widget.content, visible, _positions);
  }

  void _onTap(Offset position) {
    final (positions, layout) = (_positions, _layout);
    if (positions == null || layout == null) return;

    final id = layout.carParkAt(position, reach: _reach);
    if (id != null) return widget.onCarPark(id);
    widget.onPlace(positions.toPoint(position));
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: context.l10n.mapLabel,
      container: true,
      explicitChildNodes: true,
      child: Listener(
        onPointerDown: (_) => _focus!.touch(),
        child: widget.canvas.build(
          colors: context.colors,
          area: _focus!.area,
          covered: widget.covered,
          onTap: _onTap,
          overlay: (positions) {
            _positions = positions;
            return _buildOverlay(context, positions);
          },
        ),
      ),
    );
  }

  Widget _buildOverlay(BuildContext context, MapPositions positions) {
    final content = widget.content;
    final layout = _layout = MapLayout.of(
      content,
      positions,
      price: context.l10n.price,
      // Larger texts would hide the map.
      textScaler: MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.4),
    );

    return Stack(
      children: [
        Positioned.fill(
          child: IgnorePointer(
            child: CustomPaint(painter: MapPainter(layout, context.colors)),
          ),
        ),
        if (layout.destination case final pin?
            when content.destination is! CurrentLocation)
          DestinationPin(
            position: pin,
            onMoved: (position) {
              widget.onDestinationMoved(positions.toPoint(position));
            },
          ),
        for (final label in layout.labels)
          Positioned.fromRect(
            key: ValueKey(label.option.carPark.id),
            rect: label.rect,
            child: IgnorePointer(child: PriceLabel(label, layout.textScaler)),
          ),
        if (layout.handle case final handle?)
          Positioned(
            left: handle.dx,
            top: handle.dy,
            child: FractionalTranslation(
              translation: const Offset(-0.5, -0.5),
              child: RadiusHandle(
                radiusInMeters: content.radiusInMeters!,
                onChanged: widget.onRadiusChanged,
              ),
            ),
          ),
      ],
    );
  }
}
