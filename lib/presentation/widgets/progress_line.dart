import 'package:flutter/material.dart';
import 'package:ucuzpark/l10n/l10n.dart';

/// Shows below an app bar that the page is loading newer data.
class ProgressLine extends StatelessWidget implements PreferredSizeWidget {
  const ProgressLine({required this.isVisible, super.key});

  static const double _height = 4;

  final bool isVisible;

  @override
  Size get preferredSize => const Size.fromHeight(_height);

  @override
  Widget build(BuildContext context) {
    // Takes the same space when hidden, so the page does not move.
    if (!isVisible) return const SizedBox(height: _height);
    return LinearProgressIndicator(semanticsLabel: context.l10n.loading);
  }
}
