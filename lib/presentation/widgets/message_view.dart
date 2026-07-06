import 'package:flutter/material.dart';
import 'package:ucuzpark/domain/errors/api_exception.dart';
import 'package:ucuzpark/l10n/l10n.dart';

/// A message that takes the place of content, such as an error.
class MessageView extends StatelessWidget {
  const MessageView({
    required this.icon,
    required this.title,
    required this.body,
    this.action,
    super.key,
  });

  final IconData icon;
  final String title;
  final String body;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: Column(
          children: [
            Icon(icon, size: 48, color: theme.colorScheme.primary),
            const SizedBox(height: 16),
            Text(
              title,
              style: theme.textTheme.titleLarge,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              body,
              style: theme.textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
            if (action case final action?) ...[
              const SizedBox(height: 24),
              action,
            ],
          ],
        ),
      ),
    );
  }
}

/// Explains why loading failed and offers to try again.
class ErrorView extends StatelessWidget {
  const ErrorView({required this.error, required this.onRetry, super.key});

  final ApiException error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final (icon, title, body) = switch (error) {
      NoConnectionException() => (
        Icons.wifi_off,
        l10n.errorNoConnectionTitle,
        l10n.errorNoConnectionBody,
      ),
      ServerErrorException() => (
        Icons.cloud_off,
        l10n.errorServerTitle,
        l10n.errorServerBody,
      ),
      UnexpectedResponseException() => (
        Icons.error_outline,
        l10n.errorUnexpectedTitle,
        l10n.errorUnexpectedBody,
      ),
    };

    return MessageView(
      icon: icon,
      title: title,
      body: body,
      action: FilledButton(onPressed: onRetry, child: Text(l10n.tryAgain)),
    );
  }
}
