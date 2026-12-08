import 'package:flutter/material.dart';

class LoadingButton extends StatelessWidget {
  final String label;
  final bool loading;
  final VoidCallback? onPressed;
  final bool outlined;

  const LoadingButton({
    super.key,
    required this.label,
    required this.loading,
    required this.onPressed,
    this.outlined = false,
  });

  @override
  Widget build(BuildContext context) {
    final child = loading
        ? const SizedBox(
            height: 22,
            width: 22,
            child: CircularProgressIndicator(strokeWidth: 2.4, valueColor: AlwaysStoppedAnimation(Colors.white)),
          )
        : Text(label);

    if (outlined) {
      return OutlinedButton(onPressed: loading ? null : onPressed, child: loading
          ? SizedBox(
              height: 22, width: 22,
              child: CircularProgressIndicator(strokeWidth: 2.4, valueColor: AlwaysStoppedAnimation(Theme.of(context).colorScheme.primary)),
            )
          : Text(label));
    }

    return ElevatedButton(onPressed: loading ? null : onPressed, child: child);
  }
}
