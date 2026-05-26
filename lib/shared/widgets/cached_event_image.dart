import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import 'app_loading.dart';

class CachedEventImage extends StatelessWidget {
  const CachedEventImage({
    super.key,
    required this.imageUrl,
    this.fit = BoxFit.cover,
    this.aspectRatio,
    this.borderRadius,
  });

  final String imageUrl;
  final BoxFit fit;
  final double? aspectRatio;
  final BorderRadius? borderRadius;

  @override
  Widget build(BuildContext context) {
    final dpr = MediaQuery.devicePixelRatioOf(context);
  final width = MediaQuery.sizeOf(context).width;
    final memCacheWidth = (width * dpr).round().clamp(200, 1200);

    Widget image;
    if (imageUrl.isEmpty) {
      image = _placeholder(context);
    } else {
      image = CachedNetworkImage(
        imageUrl: imageUrl,
        fit: fit,
        memCacheWidth: memCacheWidth,
        placeholder: (_, __) => const AppLoading.skeleton(height: 160),
        errorWidget: (_, __, ___) => _placeholder(context),
      );
    }

    if (borderRadius != null) {
      image = ClipRRect(borderRadius: borderRadius!, child: image);
    }

    if (aspectRatio != null) {
      return AspectRatio(aspectRatio: aspectRatio!, child: image);
    }

    return image;
  }

  Widget _placeholder(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      color: scheme.primaryContainer,
      alignment: Alignment.center,
      child: Icon(
        Icons.event_rounded,
        size: 40,
        color: scheme.onPrimaryContainer,
      ),
    );
  }
}
