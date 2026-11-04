import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../widgets/app_snackbar.dart';

/// Opens the dialer for [mobile].
Future<void> callNumber(BuildContext context, String mobile) async {
  final opened = await _launch(Uri(scheme: 'tel', path: mobile));
  if (!opened && context.mounted) context.showMessage('Could not open the phone app.');
}

/// Opens [url] in an external app (browser / PDF viewer).
Future<void> openExternalUrl(BuildContext context, String url) async {
  final uri = Uri.tryParse(url);
  final opened = uri != null && await _launch(uri);
  if (!opened && context.mounted) context.showMessage('Could not open this file.');
}

Future<bool> _launch(Uri uri) async {
  try {
    return await launchUrl(uri, mode: LaunchMode.externalApplication);
  } catch (_) {
    return false;
  }
}
