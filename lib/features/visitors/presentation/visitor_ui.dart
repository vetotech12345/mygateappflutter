import 'package:flutter/material.dart';

import '../../../l10n/l10n.dart';
import '../../../core/widgets/status_tone.dart';
import '../domain/visitor.dart';

extension VisitorStatusUi on VisitorStatus {
  String get label => switch (this) {
        VisitorStatus.pending => CurrentStrings.value.visitorStatusPending,
        VisitorStatus.approved => CurrentStrings.value.visitorStatusApproved,
        VisitorStatus.rejected => CurrentStrings.value.visitorStatusRejected,
        VisitorStatus.preApproved => CurrentStrings.value.visitorStatusPreApproved,
        VisitorStatus.checkedIn => CurrentStrings.value.visitorStatusInside,
        VisitorStatus.checkedOut => CurrentStrings.value.visitorStatusExited,
        VisitorStatus.cancelled => CurrentStrings.value.visitorStatusCancelled,
        VisitorStatus.expired => CurrentStrings.value.visitorStatusExpired,
      };

  StatusTone get tone => switch (this) {
        VisitorStatus.pending => StatusTone.warning,
        VisitorStatus.approved => StatusTone.success,
        VisitorStatus.rejected => StatusTone.danger,
        VisitorStatus.preApproved => StatusTone.info,
        VisitorStatus.checkedIn => StatusTone.primary,
        VisitorStatus.checkedOut || VisitorStatus.cancelled || VisitorStatus.expired => StatusTone.neutral,
      };

  IconData get icon => switch (this) {
        VisitorStatus.pending => Icons.hourglass_top_rounded,
        VisitorStatus.approved => Icons.check_circle_outline_rounded,
        VisitorStatus.rejected => Icons.block_rounded,
        VisitorStatus.preApproved => Icons.event_available_outlined,
        VisitorStatus.checkedIn => Icons.login_rounded,
        VisitorStatus.checkedOut => Icons.logout_rounded,
        VisitorStatus.cancelled => Icons.cancel_outlined,
        VisitorStatus.expired => Icons.timer_off_outlined,
      };
}

IconData visitorTypeIcon(String code) => switch (code) {
      'GUEST' => Icons.person_outline_rounded,
      'FAMILY' => Icons.family_restroom_rounded,
      'SERVICE' => Icons.handyman_outlined,
      'CAB' => Icons.local_taxi_outlined,
      _ => Icons.badge_outlined,
    };
