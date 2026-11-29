import 'package:flutter/material.dart';

import '../../l10n/l10n.dart';
import '../errors/app_exception.dart';

extension AppSnackbar on BuildContext {
  void showMessage(String message, {String? actionLabel, VoidCallback? onAction}) {
    final messenger = ScaffoldMessenger.maybeOf(this);
    if (messenger == null) return;
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          action: actionLabel == null || onAction == null
              ? null
              : SnackBarAction(label: actionLabel, onPressed: onAction),
        ),
      );
  }

  void showError(Object error) => showMessage(AppException.from(error).localizedMessage(l10n));
}
