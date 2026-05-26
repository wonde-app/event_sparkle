import 'package:flutter/material.dart';

import '../../core/design_system/app_spacing.dart';
import 'app_button.dart';

class AppErrorState extends StatelessWidget {
  const AppErrorState({
    super.key,
    required this.message,
    this.onRetry,
    this.error,
  });

  final String message;
  final VoidCallback? onRetry;
  final Object? error;

  factory AppErrorState.fromError(
    Object error, {
    VoidCallback? onRetry,
  }) {
    final raw = error.toString().replaceFirst('Exception: ', '').trim();
    final message = raw.isEmpty ? 'Something went wrong. Please try again.' : raw;
    return AppErrorState(
      message: message,
      onRetry: onRetry,
      error: error,
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xxl),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.error_outline_rounded, size: 48, color: scheme.error),
            const SizedBox(height: AppSpacing.md),
            Text(
              message,
              style: Theme.of(context).textTheme.bodyLarge,
              textAlign: TextAlign.center,
            ),
            if (onRetry != null) ...[
              const SizedBox(height: AppSpacing.lg),
              AppButton.primary(
                label: 'Retry',
                onPressed: onRetry,
                expand: false,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
