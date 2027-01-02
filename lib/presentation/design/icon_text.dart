import 'package:flutter/widgets.dart';
import 'package:ucuzpark/presentation/design/app_icon.dart';

/// A short text with a picture in front.
class const IconText(
  final AppIcons icon,
  final String text, {

  /// Its color is also that of the picture.
  required final TextStyle style,

  super.key,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final size = style.fontSize!;

    return Row(
      mainAxisSize: .min,
      spacing: size * 0.3,
      children: [
        AppIcon(icon, size: size * 1.1, color: style.color),
        Flexible(child: Text(text, style: style)),
      ],
    );
  }
}
