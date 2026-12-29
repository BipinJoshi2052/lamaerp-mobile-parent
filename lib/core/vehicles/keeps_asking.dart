import 'dart:async';

import 'package:flutter/material.dart';

/// Calls [ask] every 8 seconds, but only while [child] is on the page in front. The server itself looks
/// that often, so asking more often gains nothing. It also asks at once when the app is opened again.
class KeepsAsking extends StatefulWidget {
  final VoidCallback ask;
  final Widget child;
  const KeepsAsking({super.key, required this.ask, required this.child});

  @override
  State<KeepsAsking> createState() => _KeepsAskingState();
}

class _KeepsAskingState extends State<KeepsAsking> with WidgetsBindingObserver {
  late final Timer _timer;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _timer = Timer.periodic(const Duration(seconds: 8), (_) => _ask());
  }

  @override
  void dispose() {
    _timer.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _ask();
  }

  void _ask() {
    final state = WidgetsBinding.instance.lifecycleState;
    final inFront = state == null || state == AppLifecycleState.resumed;
    if (mounted && inFront && (ModalRoute.of(context)?.isCurrent ?? true)) widget.ask();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
