import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app_empty_state.dart';
import 'app_error_state.dart';
import 'app_loading.dart';

class AsyncValueWidget<T> extends StatelessWidget {
  const AsyncValueWidget({
    super.key,
    required this.value,
    required this.data,
    this.loading,
    this.error,
    this.empty,
    this.onRetry,
  });

  final AsyncValue<T> value;
  final Widget Function(T data) data;
  final Widget Function()? loading;
  final Widget Function(Object error, StackTrace stack)? error;
  final Widget Function()? empty;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return value.when(
      loading: () => loading?.call() ?? const AppLoading(),
      error: (err, stack) =>
          error?.call(err, stack) ??
          AppErrorState.fromError(err, onRetry: onRetry),
      data: (item) {
        if (item == null) {
          return empty?.call() ??
              const AppEmptyState(
                icon: Icons.inbox_outlined,
                title: 'Nothing here yet',
              );
        }
        if (item is Iterable && item.isEmpty) {
          return empty?.call() ??
              const AppEmptyState(
                icon: Icons.inbox_outlined,
                title: 'Nothing here yet',
              );
        }
        return data(item);
      },
    );
  }
}
