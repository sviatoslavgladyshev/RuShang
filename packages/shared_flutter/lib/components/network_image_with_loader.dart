import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../constants.dart';
import 'skleton/skelton.dart';

class NetworkImageWithLoader extends StatelessWidget {
  final BoxFit fit;

  const NetworkImageWithLoader(
    this.src, {
    super.key,
    this.fit = BoxFit.cover,
    this.radius = defaultPadding,
  });

  final String src;
  final double radius;

  Widget _buildFallback(BuildContext context) {
    final theme = Theme.of(context);
    final borderRadius = BorderRadius.all(Radius.circular(radius));
    return Container(
      decoration: BoxDecoration(
        color:
            theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.55),
        borderRadius: borderRadius,
      ),
      alignment: Alignment.center,
      child: Icon(
        Icons.storefront_outlined,
        color: theme.colorScheme.onSurfaceVariant,
        size: 28,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final normalizedSrc = src.trim();

    return ClipRRect(
      borderRadius: BorderRadius.all(Radius.circular(radius)),
      child: normalizedSrc.isEmpty
          ? _buildFallback(context)
          : CachedNetworkImage(
              fit: fit,
              imageUrl: normalizedSrc,
              imageBuilder: (context, imageProvider) => Container(
                decoration: BoxDecoration(
                  image: DecorationImage(
                    image: imageProvider,
                    fit: fit,
                  ),
                ),
              ),
              placeholder: (context, url) => const Skeleton(),
              errorWidget: (context, url, error) => _buildFallback(context),
            ),
    );
  }
}
