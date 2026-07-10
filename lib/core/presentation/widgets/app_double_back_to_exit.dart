import 'package:flutter/material.dart';

class DoubleBackToExit extends StatefulWidget {
  const DoubleBackToExit({
    required this.child,
    required this.onExit,
    this.interval = const Duration(seconds: 2),
    this.message = 'Presiona atrás nuevamente para salir.',
    super.key,
  });

  final Widget child;
  final Future<void> Function() onExit;
  final Duration interval;
  final String message;

  @override
  State<DoubleBackToExit> createState() => _DoubleBackToExitState();
}

class _DoubleBackToExitState extends State<DoubleBackToExit> {
  DateTime? _lastBackPressedAt;

  void _onBackPressed() async {
    final now = DateTime.now();
    final lastBackPressedAt = _lastBackPressedAt;

    final shouldExit = lastBackPressedAt != null && now.difference(lastBackPressedAt) <= widget.interval;

    if (shouldExit) {
      await widget.onExit();
      return;
    }

    _lastBackPressedAt = now;

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(widget.message), duration: widget.interval));
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;

        _onBackPressed();
      },
      child: widget.child,
    );
  }
}
