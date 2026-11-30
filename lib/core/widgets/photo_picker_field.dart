import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../l10n/l10n.dart';
import '../../app/theme/app_spacing.dart';
import '../constants/app_constants.dart';
import 'app_snackbar.dart';
import 'app_text_field.dart';

/// Optional photo capture (camera or gallery) with preview and remove.
/// Reports the local file path; uploading is the repository's job.
class PhotoPickerField extends StatelessWidget {
  const PhotoPickerField({
    super.key,
    required this.label,
    required this.path,
    required this.onChanged,
    this.allowGallery = true,
    this.helper,
  });

  final String label;
  final String? path;
  final ValueChanged<String?> onChanged;
  final bool allowGallery;
  final String? helper;

  Future<void> _pick(BuildContext context) async {
    ImageSource? source = ImageSource.camera;
    if (allowGallery) {
      source = await showModalBottomSheet<ImageSource>(
        context: context,
        builder: (context) => SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.photo_camera_outlined),
                title: Text(context.l10n.takePhoto),
                onTap: () => Navigator.of(context).pop(ImageSource.camera),
              ),
              ListTile(
                leading: const Icon(Icons.photo_library_outlined),
                title: Text(context.l10n.chooseFromGallery),
                onTap: () => Navigator.of(context).pop(ImageSource.gallery),
              ),
              const SizedBox(height: AppSpacing.sm),
            ],
          ),
        ),
      );
    }
    if (source == null) return;
    try {
      final file = await ImagePicker().pickImage(
        source: source,
        maxWidth: AppConstants.imageMaxDimension,
        maxHeight: AppConstants.imageMaxDimension,
        imageQuality: AppConstants.imageQuality,
      );
      if (file != null) onChanged(file.path);
    } catch (_) {
      if (context.mounted) {
        context.showMessage(context.l10n.cameraUnavailable);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final hasPhoto = path != null && path!.isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        FieldLabel(label, isOptional: true),
        Row(
          children: [
            InkWell(
              onTap: () => _pick(context),
              borderRadius: AppRadius.lgAll,
              child: Container(
                width: AppSizes.imagePreview,
                height: AppSizes.imagePreview,
                decoration: BoxDecoration(
                  color: scheme.surfaceContainerLow,
                  borderRadius: AppRadius.lgAll,
                  border: Border.all(color: scheme.outline),
                ),
                clipBehavior: Clip.antiAlias,
                child: hasPhoto && !kIsWeb
                    ? Image.file(File(path!), fit: BoxFit.cover)
                    : Icon(Icons.add_a_photo_outlined, color: scheme.onSurfaceVariant, size: AppSizes.iconLg),
              ),
            ),
            const SizedBox(width: AppSpacing.lg),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    hasPhoto ? context.l10n.photoAdded : (helper ?? context.l10n.tapToAddPhoto),
                    style: theme.textTheme.bodyMedium,
                  ),
                  if (hasPhoto)
                    TextButton.icon(
                      onPressed: () => onChanged(null),
                      icon: const Icon(Icons.delete_outline_rounded, size: AppSizes.iconSm),
                      label: Text(context.l10n.remove),
                    ),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }
}
