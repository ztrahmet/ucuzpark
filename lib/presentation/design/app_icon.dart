import 'dart:math';

import 'package:flutter/widgets.dart';
import 'package:ucuzpark/presentation/design/app_theme.dart';

/// The icons of the app: lines in a square of 24, written as SVG paths.
enum AppIcons(final String _path) {
  back('M15 5l-7 7 7 7'),
  next('M9 5l7 7-7 7'),
  close('M6 6l12 12M18 6L6 18'),
  check('M5 12.5l4.5 4.5L19 7.5'),
  search('M11 4a7 7 0 1 0 0 14 7 7 0 0 0 0-14zM16 16l4 4'),
  settings(
    'M12.22 2h-.44a2 2 0 0 0-2 2v.18a2 2 0 0 1-1 1.73l-.43.25a2 2 0 0 1-2 0'
    ' l-.15-.08a2 2 0 0 0-2.73.73l-.22.38a2 2 0 0 0 .73 2.73l.15.1a2 2 0 0 1 '
    ' 1 1.72v.51a2 2 0 0 1-1 1.74l-.15.09a2 2 0 0 0-.73 2.73l.22.38a2 2 0 0 0 '
    ' 2.73.73l.15-.08a2 2 0 0 1 2 0l.43.25a2 2 0 0 1 1 1.73V20a2 2 0 0 0 2 2'
    ' h.44a2 2 0 0 0 2-2v-.18a2 2 0 0 1 1-1.73l.43-.25a2 2 0 0 1 2 0l.15.08'
    ' a2 2 0 0 0 2.73-.73l.22-.39a2 2 0 0 0-.73-2.73l-.15-.08a2 2 0 0 1-1-1.74'
    ' v-.5a2 2 0 0 1 1-1.74l.15-.09a2 2 0 0 0 .73-2.73l-.22-.38a2 2 0 0 0-2.73'
    ' -.73l-.15.08a2 2 0 0 1-2 0l-.43-.25a2 2 0 0 1-1-1.73V4a2 2 0 0 0-2-2z'
    ' M12 9a3 3 0 1 0 0 6 3 3 0 0 0 0-6z',
  ),
  location('M20 4L4 11l7 2 2 7z'),
  place(
    'M12 21s7-6.5 7-11.5a7 7 0 1 0-14 0C5 14.5 12 21 12 21z'
    ' M12 12a2.5 2.5 0 1 0 0-5 2.5 2.5 0 0 0 0 5z',
  ),
  night('M19 14.5A8 8 0 0 1 9.5 5a8 8 0 1 0 9.5 9.5z'),
  clock('M12 4a8 8 0 1 0 0 16 8 8 0 0 0 0-16zM12 8v4l3 2'),
  calendar('M5 6h14v14H5zM5 10.5h14M9 3.5V7M15 3.5V7'),
  warning('M12 4l9 16H3zM12 10v4M12 17v.1'),
  lock('M6 11h12v9H6zM8 11V8a4 4 0 0 1 8 0v3'),
  offline(
    'M4 4l16 16M5 12a10 10 0 0 1 4-2.5M2 8.5A15 15 0 0 1 6 6'
    ' M12 6a15 15 0 0 1 10 3M15.5 10.5A10 10 0 0 1 19 12'
    ' M9 15.5a4.5 4.5 0 0 1 6 0M12 19v.1',
  ),
  directions('M12 3l9 9-9 9-9-9zM9 14v-3h6M13 9l2 2-2 2'),
  distance('M5 19L19 5M5 15v4h4M15 5h4v4'),
  widen('M8 7l-5 5 5 5M16 7l5 5-5 5'),
  covered('M4 11l8-6 8 6M6 10v9h12v-9M9 19v-5h6v5'),
  openAir('M5 19h14M7 19V5h6a4 4 0 0 1 0 8H7'),
  onStreet('M8 4L5 20M16 4l3 16M12 5v3M12 11v3M12 17v3'),
  train(
    'M7 4h10a2 2 0 0 1 2 2v8a3 3 0 0 1-3 3H8a3 3 0 0 1-3-3V6a2 2 0 0 1 2-2z'
    ' M5 11h14M9 14v.1M15 14v.1M8 17l-2 3M16 17l2 3',
  ),
  plus('M6 12h12M12 6v12'),
  minus('M6 12h12'),
  link('M8 7h9v9M17 7L7 17');

  Path get path => parseSvgPath(_path);
}

class const AppIcon(
  final AppIcons icon, {
  final double size = 20,

  /// The color of the text around it by default.
  final Color? color,

  super.key,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: .square(size),
      painter: _IconPainter(
        icon,
        color ?? DefaultTextStyle.of(context).style.color ?? context.colors.ink,
      ),
    );
  }
}

class const _IconPainter(final AppIcons icon, final Color color)
    extends CustomPainter {
  static final _paths = <AppIcons, Path>{};

  @override
  void paint(Canvas canvas, Size size) {
    final path = _paths[icon] ??= icon.path;
    canvas
      ..scale(size.width / 24)
      ..drawPath(
        path,
        Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round,
      );
  }

  @override
  bool shouldRepaint(_IconPainter oldDelegate) {
    return icon != oldDelegate.icon || color != oldDelegate.color;
  }
}

/// Reads the part of the SVG path language that the icons use.
Path parseSvgPath(String text) {
  final path = Path();
  var at = Offset.zero;
  var start = Offset.zero;

  for (final command in _command.allMatches(text)) {
    final letter = command[1]!;
    final isRelative = letter == letter.toLowerCase();
    final numbers = [
      for (final number in _number.allMatches(command[2]!))
        double.parse(number[0]!),
    ];
    Offset point(int index, Offset from) {
      final point = Offset(numbers[index], numbers[index + 1]);
      return isRelative ? from + point : point;
    }

    switch (letter.toUpperCase()) {
      case 'M':
        at = start = point(0, at);
        path.moveTo(at.dx, at.dy);
        for (var i = 2; i < numbers.length; i += 2) {
          at = point(i, at);
          path.lineTo(at.dx, at.dy);
        }
      case 'L':
        for (var i = 0; i < numbers.length; i += 2) {
          at = point(i, at);
          path.lineTo(at.dx, at.dy);
        }
      case 'H':
        at = Offset(isRelative ? at.dx + numbers[0] : numbers[0], at.dy);
        path.lineTo(at.dx, at.dy);
      case 'V':
        at = Offset(at.dx, isRelative ? at.dy + numbers[0] : numbers[0]);
        path.lineTo(at.dx, at.dy);
      case 'A':
        for (var i = 0; i < numbers.length; i += 7) {
          final end = point(i + 5, at);
          path.arcToPoint(
            end,
            radius: Radius.elliptical(numbers[i], numbers[i + 1]),
            rotation: numbers[i + 2] * pi / 180,
            largeArc: numbers[i + 3] == 1,
            clockwise: numbers[i + 4] == 1,
          );
          at = end;
        }
      case 'C':
        for (var i = 0; i < numbers.length; i += 6) {
          final (a, b) = (point(i, at), point(i + 2, at));
          final end = point(i + 4, at);
          path.cubicTo(a.dx, a.dy, b.dx, b.dy, end.dx, end.dy);
          at = end;
        }
      // Only used right after a move, where the first control point is the
      // start.
      case 'S':
        final (b, end) = (point(0, at), point(2, at));
        path.cubicTo(at.dx, at.dy, b.dx, b.dy, end.dx, end.dy);
        at = end;
      case 'Z':
        path.close();
        at = start;
    }
  }
  return path;
}

final _command = RegExp('([MLHVACSZmlhvacsz])([^MLHVACSZmlhvacsz]*)');
final _number = RegExp(r'-?(?:\d+\.\d+|\.\d+|\d+)');
