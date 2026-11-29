import 'package:flutter/material.dart';

import '../../l10n/l10n.dart';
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
    final l10n = context.l10n;
    final exception = AppException.from(error);
    final (icon, title) = switch (exception) {
      NetworkException() => (Icons.wifi_off_rounded, l10n.errorNoInternet),
      RequestTimeoutException() => (Icons.hourglass_empty_rounded, l10n.errorTimeout),
      ForbiddenException() => (Icons.lock_outline_rounded, l10n.errorAccessDenied),
      NotFoundException() => (Icons.search_off_rounded, l10n.errorNotFound),
      UnauthorizedException() => (Icons.lock_clock_outlined, l10n.errorSessionExpired),
      FeatureUnavailableException() => (Icons.construction_rounded, l10n.errorNotAvailable),
      _ => (Icons.error_outline_rounded, l10n.errorCouldNotLoad),
    };
    return EmptyState(
      icon: icon,
      title: title,
      message: exception.localizedMessage(l10n),
      tone: StatusTone.danger,
      actionLabel: onRetry == null ? null : l10n.tryAgain,
      onAction: onRetry,
      compact: compact,
    );
  }
}
