import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/config/app_config.dart';
import '../../core/widgets/gradient_header.dart';
import '../../core/widgets/status_chip.dart';
import '../../core/widgets/status_tone.dart';

/// Marks screens that show mock data. Renders nothing in real-API builds.
class DemoModeBadge extends ConsumerWidget {
  const DemoModeBadge({super.key, this.onGradient = false});

  final bool onGradient;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!ref.watch(appConfigProvider).useMockData) return const SizedBox.shrink();
    if (onGradient) return const HeroPill(label: 'Demo data', icon: Icons.science_outlined);
    return const StatusChip(label: 'Demo data', tone: StatusTone.highlight, icon: Icons.science_outlined, dense: true);
  }
}
