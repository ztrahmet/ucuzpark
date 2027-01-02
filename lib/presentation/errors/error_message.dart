import 'package:flutter/widgets.dart';
import 'package:ucuzpark/domain/errors/api_exception.dart';
import 'package:ucuzpark/l10n/l10n.dart';
import 'package:ucuzpark/presentation/design/app_icon.dart';
import 'package:ucuzpark/presentation/design/buttons.dart';
import 'package:ucuzpark/presentation/design/message_view.dart';

/// Explains why there is nothing to show, and offers to try again.
class const ErrorMessage(
  final ApiException error, {
  required final VoidCallback onRetry,
  super.key,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final (icon, title, body) = switch (error) {
      NoConnectionException() => (
        AppIcons.offline,
        l10n.errorNoConnectionTitle,
        l10n.errorNoConnectionBody,
      ),
      ServerErrorException() => (
        AppIcons.warning,
        l10n.errorServerTitle,
        l10n.errorServerBody,
      ),
      UnexpectedResponseException() => (
        AppIcons.warning,
        l10n.errorUnexpectedTitle,
        l10n.errorUnexpectedBody,
      ),
    };

    return MessageView(
      icon: icon,
      title: title,
      body: body,
      action: MainButton(text: l10n.tryAgain, onTap: onRetry),
    );
  }
}
