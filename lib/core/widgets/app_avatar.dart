import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../app/theme/app_spacing.dart';
import '../utils/formatters.dart';
import 'status_tone.dart';

/// Photo avatar with an initials fallback. Accepts network URLs and, on
/// mobile, local file paths (photos captured in mock mode).
class AppAvatar extends StatelessWidget {
  const AppAvatar({
    super.key,
    required this.name,
    this.imageUrl,
    this.size = AppSizes.avatarMd,
    this.tone = StatusTone.primary,
    this.square = false,
  });

  final String name;
  final String? imageUrl;
  final double size;
  final StatusTone tone;
  final bool square;

  @override
  Widget build(BuildContext context) {
    final colors = tone.resolve(context);
    final radius = square ? BorderRadius.circular(size * 0.28) : BorderRadius.circular(size);
    final fallback = Center(
      child: Text(
        Formatters.initials(name),
        style: Theme.of(context).textTheme.titleSmall?.copyWith(color: colors.foreground, fontSize: size * 0.36),
      ),
    );

    Widget? image;
    final source = imageUrl;
    if (source != null && source.isNotEmpty) {
      if (source.startsWith('http')) {
        image = Image.network(
          source,
          fit: BoxFit.cover,
          errorBuilder: (_, _, _) => fallback,
        );
      } else if (!kIsWeb) {
        image = Image.file(File(source), fit: BoxFit.cover, errorBuilder: (_, _, _) => fallback);
      }
    }

    return Semantics(
      label: '$name photo',
      image: true,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(color: colors.background, borderRadius: radius),
        clipBehavior: Clip.antiAlias,
        child: image ?? fallback,
      ),
    );
  }
}
