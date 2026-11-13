import 'package:flutter/material.dart';

import '../errors/app_exception.dart';
import 'empty_state.dart';
import 'status_tone.dart';

/// Full-area error with a retry action. Accepts any thrown object.
class ErrorView extends StatelessWidget {
  const ErrorView({super.key, required this.error, this.onRetry, this.compact = false});

  final Object error;
  final VoidCallback? onRetry;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final exception = AppException.from(error);
    final (icon, title) = switch (exception) {
      NetworkException() => (Icons.wifi_off_rounded, 'No internet connection'),
      RequestTimeoutException() => (Icons.hourglass_empty_rounded, 'Request timed out'),
      ForbiddenException() => (Icons.lock_outline_rounded, 'Access denied'),
      NotFoundException() => (Icons.search_off_rounded, 'Not found'),
      UnauthorizedException() => (Icons.lock_clock_outlined, 'Session expired'),
      FeatureUnavailableException() => (Icons.construction_rounded, 'Not available yet'),
      _ => (Icons.error_outline_rounded, "Couldn't load this"),
    };
    return EmptyState(
      icon: icon,
      title: title,
      message: exception.message,
      tone: StatusTone.danger,
      actionLabel: onRetry == null ? null : 'Try again',
      onAction: onRetry,
      compact: compact,
    );
  }
}
