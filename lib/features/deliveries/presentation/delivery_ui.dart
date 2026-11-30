import 'package:flutter/material.dart';

import '../../../l10n/l10n.dart';
import '../../../core/widgets/status_tone.dart';
import '../domain/delivery.dart';

extension DeliveryStatusUi on DeliveryStatus {
  String get label => switch (this) {
        DeliveryStatus.pending => CurrentStrings.value.deliveryStatusPending,
        DeliveryStatus.approved => CurrentStrings.value.deliveryStatusApproved,
        DeliveryStatus.rejected => CurrentStrings.value.deliveryStatusRejected,
        DeliveryStatus.leftAtGate => CurrentStrings.value.deliveryStatusLeftAtGate,
        DeliveryStatus.entered => CurrentStrings.value.deliveryStatusEntered,
        DeliveryStatus.completed => CurrentStrings.value.deliveryStatusCompleted,
        DeliveryStatus.cancelled => CurrentStrings.value.deliveryStatusCancelled,
      };

  StatusTone get tone => switch (this) {
        DeliveryStatus.pending => StatusTone.warning,
        DeliveryStatus.approved => StatusTone.success,
        DeliveryStatus.rejected => StatusTone.danger,
        DeliveryStatus.leftAtGate => StatusTone.info,
        DeliveryStatus.entered => StatusTone.primary,
        DeliveryStatus.completed || DeliveryStatus.cancelled => StatusTone.neutral,
      };
}

IconData deliveryCategoryIcon(String code) => switch (code) {
      'FOOD' => Icons.fastfood_outlined,
      'GROCERY' => Icons.local_grocery_store_outlined,
      'COURIER' => Icons.markunread_mailbox_outlined,
      'ECOMMERCE' => Icons.shopping_bag_outlined,
      _ => Icons.inventory_2_outlined,
    };
