import 'package:flutter/widgets.dart';
import 'package:ucuzpark/presentation/design/app_icon.dart';
import 'package:ucuzpark/presentation/design/app_theme.dart';

/// A message that takes the place of content, such as an error.
class const MessageView({
  required final AppIcons icon,
  required final String title,
  required final String body,
  final Widget? action,
  super.key,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const .symmetric(horizontal: 16, vertical: 28),
      // Screen readers read it as soon as it appears.
      child: Semantics(
        liveRegion: true,
        child: Column(
          children: [
            AppIcon(icon, size: 44),
            const SizedBox(height: 14),
            Text(title, style: AppText.title, textAlign: .center),
            const SizedBox(height: 6),
            Text(
              body,
              style: AppText.body.copyWith(color: context.colors.muted),
              textAlign: .center,
            ),
            if (action case final action?) ...[
              const SizedBox(height: 20),
              action,
            ],
          ],
        ),
      ),
    );
  }
}
