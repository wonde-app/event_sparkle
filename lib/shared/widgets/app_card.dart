import 'package:flutter/material.dart';

import '../../core/design_system/app_radius.dart';
import '../../core/design_system/app_shadows.dart';

enum AppCardVariant { elevated, outlined, flat }

class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.child,
    this.variant = AppCardVariant.elevated,
    this.onTap,
    this.padding,
    this.margin,
  });

  final Widget child;
  final AppCardVariant variant;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final content = Padding(
      padding: padding ?? const EdgeInsets.all(16),
      child: child,
    );

    final decoration = switch (variant) {
      AppCardVariant.elevated => BoxDecoration(
          color: scheme.surfaceContainerLow,
          borderRadius: AppRadius.lgBorder,
          boxShadow: AppShadows.subtle(scheme.shadow),
        ),
      AppCardVariant.outlined => BoxDecoration(
          color: scheme.surface,
          borderRadius: AppRadius.lgBorder,
          border: Border.all(color: scheme.outlineVariant),
        ),
      AppCardVariant.flat => BoxDecoration(
          color: scheme.surfaceContainerHighest,
          borderRadius: AppRadius.lgBorder,
        ),
    };

    Widget card = Container(
      margin: margin,
      decoration: decoration,
      clipBehavior: Clip.antiAlias,
      child: content,
    );

    if (onTap != null) {
      card = Material(
        color: Colors.transparent,
        child: InkWell(onTap: onTap, child: card),
      );
    }

    return card;
  }
}
