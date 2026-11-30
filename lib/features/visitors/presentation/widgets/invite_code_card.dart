import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../l10n/l10n.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../domain/visitor.dart';

/// Shows a pre-approved visitor's invite code and validity window.
class InviteCodeCard extends StatelessWidget {
  const InviteCodeCard({super.key, required this.visitor, this.societyName, this.allowCopy = true});

  final Visitor visitor;
  final String? societyName;
  final bool allowCopy;

  static String shareText(Visitor visitor, String? societyName) {
    final where = [?societyName, visitor.flat.label].join(', ');
    final from = visitor.validFrom;
    final until = visitor.validUntil;
    final window = from != null && until != null
        ? ' Valid ${Formatters.smartDateTime(from)} – ${Formatters.smartDateTime(until)}.'
        : '';
    return 'Hi ${visitor.name}, you are invited to $where. Show this code at the gate: ${visitor.passCode}.$window';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final semantic = context.semanticColors;
    final code = visitor.passCode ?? '------';
    final from = visitor.validFrom;
    final until = visitor.validUntil;

    return Container(
      padding: AppSpacing.cardPadding,
      decoration: BoxDecoration(gradient: semantic.heroGradient, borderRadius: AppRadius.lgAll),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(context.l10n.inviteCodeLabel, style: theme.textTheme.labelLarge?.copyWith(color: semantic.onHeroMuted)),
          const SizedBox(height: AppSpacing.xs),
          Row(
            children: [
              Expanded(
                child: Semantics(
                  label: context.l10n.inviteCodeSemantics(code.split('').join(' ')),
                  excludeSemantics: true,
                  child: Text(
                    code.split('').join(' '),
                    style: theme.textTheme.displaySmall?.copyWith(color: semantic.onHero),
                  ),
                ),
              ),
              if (allowCopy && visitor.passCode != null)
                IconButton(
                  tooltip: context.l10n.copyInviteMessage,
                  color: semantic.onHero,
                  icon: Icon(Icons.copy_rounded, color: semantic.onHero),
                  onPressed: () async {
                    await Clipboard.setData(ClipboardData(text: shareText(visitor, societyName)));
                    if (context.mounted) context.showMessage(context.l10n.inviteMessageCopiedPaste);
                  },
                ),
            ],
          ),
          if (from != null && until != null) ...[
            const SizedBox(height: AppSpacing.sm),
            Text(
              context.l10n.validFromTo(Formatters.smartDateTime(from), Formatters.smartDateTime(until)),
              style: theme.textTheme.bodyMedium?.copyWith(color: semantic.onHero),
            ),
          ],
          const SizedBox(height: AppSpacing.xs),
          Text(
            context.l10n.inviteNoApprovalNeeded,
            style: theme.textTheme.bodySmall?.copyWith(color: semantic.onHeroMuted),
          ),
        ],
      ),
    );
  }
}
