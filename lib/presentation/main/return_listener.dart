import 'package:flutter/widgets.dart';

/// Calls [onReturn] when the user comes back to the app, for example from the
/// maps app. What the page shows may be old by then.
class const ReturnListener({
  required final VoidCallback onReturn,
  required final Widget child,
  super.key,
}) extends StatefulWidget {
  @override
  State<ReturnListener> createState() => _ReturnListenerState();
}

class _ReturnListenerState extends State<ReturnListener> {
  late final AppLifecycleListener _listener;

  @override
  void initState() {
    super.initState();
    // Unlike onResume, this ignores dialogs and the notification shade.
    _listener = AppLifecycleListener(onRestart: () => widget.onReturn());
  }

  @override
  void dispose() {
    _listener.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
