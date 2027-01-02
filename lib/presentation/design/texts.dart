import 'package:flutter/widgets.dart';
import 'package:ucuzpark/presentation/design/app_theme.dart';

/// Less important than the text around it.
class const SmallText(
  final String text, {
  final TextAlign? textAlign,
  super.key,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      textAlign: textAlign,
      style: AppText.small.copyWith(color: context.colors.muted),
    );
  }
}

/// The name of something, and below it what it is about.
class const TitleWithDetails({
  required final String title,

  /// May be empty.
  required final String details,

  super.key,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: .start,
      children: [
        Text(title, style: AppText.label),
        if (details.isNotEmpty) SmallText(details),
      ],
    );
  }
}
