import 'package:flutter/material.dart';

import '../../../../l10n/l10n.dart';
import '../../../../core/widgets/status_tone.dart';
import '../../../vehicles/domain/vehicle.dart';
import '../../../vehicles/domain/vehicle_type.dart';
import '../../domain/guard_parking.dart';
import '../../domain/parking_common.dart';
import '../../domain/parking_models.dart';

/// Labels, icons and tones for parking enums. Backend values stay the source
/// of truth; these only decide how they look.

extension VehicleTypeUi on VehicleType {
  String get label => switch (this) {
        VehicleType.car => CurrentStrings.value.pkVehicleCar,
        VehicleType.bike => CurrentStrings.value.pkVehicleBike,
        VehicleType.scooter => CurrentStrings.value.pkVehicleScooter,
        VehicleType.other => CurrentStrings.value.pkVehicleOther,
      };

  IconData get icon => switch (this) {
        VehicleType.car => Icons.directions_car_filled_rounded,
        VehicleType.bike => Icons.two_wheeler_rounded,
        VehicleType.scooter => Icons.moped_rounded,
        VehicleType.other => Icons.airport_shuttle_rounded,
      };
}

IconData vehicleTypeIcon(VehicleType? type) => type?.icon ?? Icons.directions_car_filled_rounded;

extension VehicleRegistrationStatusUi on VehicleRegistrationStatus {
  String get label => switch (this) {
        VehicleRegistrationStatus.notSubmitted => CurrentStrings.value.pkRegNotSubmitted,
        VehicleRegistrationStatus.pending => CurrentStrings.value.pkRegPending,
        VehicleRegistrationStatus.approved => CurrentStrings.value.pkRegApproved,
        VehicleRegistrationStatus.rejected => CurrentStrings.value.pkRegRejected,
        VehicleRegistrationStatus.suspended => CurrentStrings.value.pkRegSuspended,
      };

  StatusTone get tone => switch (this) {
        VehicleRegistrationStatus.notSubmitted => StatusTone.neutral,
        VehicleRegistrationStatus.pending => StatusTone.warning,
        VehicleRegistrationStatus.approved => StatusTone.success,
        VehicleRegistrationStatus.rejected || VehicleRegistrationStatus.suspended => StatusTone.danger,
      };

  IconData get icon => switch (this) {
        VehicleRegistrationStatus.notSubmitted => Icons.edit_note_rounded,
        VehicleRegistrationStatus.pending => Icons.hourglass_top_rounded,
        VehicleRegistrationStatus.approved => Icons.verified_rounded,
        VehicleRegistrationStatus.rejected => Icons.cancel_rounded,
        VehicleRegistrationStatus.suspended => Icons.block_rounded,
      };
}

extension ParkingUsageUi on ParkingUsage {
  String get label => switch (this) {
        ParkingUsage.resident => CurrentStrings.value.pkUsageResident,
        ParkingUsage.visitor => CurrentStrings.value.pkUsageVisitor,
        ParkingUsage.paid => CurrentStrings.value.pkUsagePaid,
        ParkingUsage.society => CurrentStrings.value.pkUsageSociety,
        ParkingUsage.staff => CurrentStrings.value.pkUsageStaff,
        ParkingUsage.service => CurrentStrings.value.pkUsageService,
        ParkingUsage.emergency => CurrentStrings.value.pkUsageEmergency,
        ParkingUsage.common => CurrentStrings.value.pkUsageCommon,
        ParkingUsage.reserved => CurrentStrings.value.pkUsageReserved,
      };

  IconData get icon => switch (this) {
        ParkingUsage.resident => Icons.garage_rounded,
        ParkingUsage.visitor => Icons.people_alt_rounded,
        ParkingUsage.paid => Icons.payments_rounded,
        ParkingUsage.society => Icons.apartment_rounded,
        ParkingUsage.staff => Icons.badge_rounded,
        ParkingUsage.service => Icons.handyman_rounded,
        ParkingUsage.emergency => Icons.emergency_rounded,
        ParkingUsage.common => Icons.local_parking_rounded,
        ParkingUsage.reserved => Icons.lock_outline_rounded,
      };

  StatusTone get tone => switch (this) {
        ParkingUsage.resident => StatusTone.primary,
        ParkingUsage.visitor => StatusTone.info,
        ParkingUsage.paid => StatusTone.highlight,
        ParkingUsage.society || ParkingUsage.staff || ParkingUsage.service => StatusTone.neutral,
        ParkingUsage.emergency => StatusTone.danger,
        ParkingUsage.common => StatusTone.success,
        ParkingUsage.reserved => StatusTone.warning,
      };
}

extension VehicleCategoryUi on VehicleCategory {
  String get label => switch (this) {
        VehicleCategory.resident => CurrentStrings.value.pkCategoryResident,
        VehicleCategory.visitor => CurrentStrings.value.pkCategoryVisitor,
        VehicleCategory.paid => CurrentStrings.value.pkCategoryPaid,
        VehicleCategory.society => CurrentStrings.value.pkCategorySociety,
        VehicleCategory.staff => CurrentStrings.value.pkCategoryStaff,
        VehicleCategory.service => CurrentStrings.value.pkCategoryService,
        VehicleCategory.emergency => CurrentStrings.value.pkCategoryEmergency,
      };

  IconData get icon => switch (this) {
        VehicleCategory.resident => Icons.home_rounded,
        VehicleCategory.visitor => Icons.person_pin_circle_rounded,
        VehicleCategory.paid => Icons.payments_rounded,
        VehicleCategory.society => Icons.apartment_rounded,
        VehicleCategory.staff => Icons.badge_rounded,
        VehicleCategory.service => Icons.handyman_rounded,
        VehicleCategory.emergency => Icons.emergency_rounded,
      };

  StatusTone get tone => switch (this) {
        VehicleCategory.resident => StatusTone.primary,
        VehicleCategory.visitor => StatusTone.info,
        VehicleCategory.paid => StatusTone.highlight,
        VehicleCategory.society || VehicleCategory.staff || VehicleCategory.service => StatusTone.neutral,
        VehicleCategory.emergency => StatusTone.danger,
      };
}

extension AllocationTypeUi on AllocationType {
  String get label => switch (this) {
        AllocationType.permanent => CurrentStrings.value.pkAllocPermanent,
        AllocationType.temporary => CurrentStrings.value.pkAllocTemporary,
        AllocationType.visitor => CurrentStrings.value.pkAllocVisitor,
        AllocationType.paid => CurrentStrings.value.pkAllocPaid,
        AllocationType.society => CurrentStrings.value.pkAllocSociety,
      };
}

extension AllocationStatusUi on AllocationStatus {
  String get label => switch (this) {
        AllocationStatus.active => CurrentStrings.value.pkAllocActive,
        AllocationStatus.pending => CurrentStrings.value.pkAllocPending,
        AllocationStatus.expired => CurrentStrings.value.pkAllocExpired,
        AllocationStatus.revoked => CurrentStrings.value.pkAllocRevoked,
        AllocationStatus.suspended => CurrentStrings.value.pkAllocSuspended,
      };

  StatusTone get tone => switch (this) {
        AllocationStatus.active => StatusTone.success,
        AllocationStatus.pending => StatusTone.warning,
        AllocationStatus.expired => StatusTone.neutral,
        AllocationStatus.revoked || AllocationStatus.suspended => StatusTone.danger,
      };
}

extension PermitTypeUi on PermitType {
  String get label => switch (this) {
        PermitType.resident => CurrentStrings.value.pkPermitResident,
        PermitType.temporary => CurrentStrings.value.pkPermitTemporary,
        PermitType.visitor => CurrentStrings.value.pkPermitVisitor,
        PermitType.paidMonthly => CurrentStrings.value.pkPermitPaidMonthly,
        PermitType.society => CurrentStrings.value.pkPermitSociety,
        PermitType.staff => CurrentStrings.value.pkPermitStaff,
        PermitType.service => CurrentStrings.value.pkPermitService,
        PermitType.emergency => CurrentStrings.value.pkPermitEmergency,
      };
}

extension PermitStatusUi on PermitStatus {
  String get label => switch (this) {
        PermitStatus.active => CurrentStrings.value.pkPermitActive,
        PermitStatus.pendingPayment => CurrentStrings.value.pkPermitPendingPayment,
        PermitStatus.expired => CurrentStrings.value.pkPermitExpired,
        PermitStatus.revoked => CurrentStrings.value.pkPermitRevoked,
        PermitStatus.suspended => CurrentStrings.value.pkPermitSuspended,
      };

  StatusTone get tone => switch (this) {
        PermitStatus.active => StatusTone.success,
        PermitStatus.pendingPayment => StatusTone.warning,
        PermitStatus.expired => StatusTone.neutral,
        PermitStatus.revoked || PermitStatus.suspended => StatusTone.danger,
      };
}

extension ParkingRequestTypeUi on ParkingRequestType {
  String get label => switch (this) {
        ParkingRequestType.additionalSlot => CurrentStrings.value.pkRequestAdditionalSlot,
        ParkingRequestType.temporaryPermit => CurrentStrings.value.pkRequestTemporaryPermit,
        ParkingRequestType.visitorSlot => CurrentStrings.value.pkRequestVisitorSlot,
        ParkingRequestType.paidPermit => CurrentStrings.value.pkRequestPaidPermit,
      };

  IconData get icon => switch (this) {
        ParkingRequestType.additionalSlot => Icons.add_road_rounded,
        ParkingRequestType.temporaryPermit => Icons.timelapse_rounded,
        ParkingRequestType.visitorSlot => Icons.people_alt_rounded,
        ParkingRequestType.paidPermit => Icons.card_membership_rounded,
      };
}

extension ParkingRequestStatusUi on ParkingRequestStatus {
  String get label => switch (this) {
        ParkingRequestStatus.pending => CurrentStrings.value.pkRequestPending,
        ParkingRequestStatus.approved => CurrentStrings.value.pkRequestApproved,
        ParkingRequestStatus.rejected => CurrentStrings.value.pkRequestRejected,
        ParkingRequestStatus.expired => CurrentStrings.value.pkRequestExpired,
        ParkingRequestStatus.cancelled => CurrentStrings.value.pkRequestCancelled,
      };

  StatusTone get tone => switch (this) {
        ParkingRequestStatus.pending => StatusTone.warning,
        ParkingRequestStatus.approved => StatusTone.success,
        ParkingRequestStatus.rejected => StatusTone.danger,
        ParkingRequestStatus.expired || ParkingRequestStatus.cancelled => StatusTone.neutral,
      };
}

extension ParkingSessionStatusUi on ParkingSessionStatus {
  String get label => switch (this) {
        ParkingSessionStatus.active => CurrentStrings.value.pkSessionInside,
        ParkingSessionStatus.overstay => CurrentStrings.value.pkSessionOverstay,
        ParkingSessionStatus.completed => CurrentStrings.value.pkSessionExited,
        ParkingSessionStatus.cancelled => CurrentStrings.value.pkSessionCancelled,
      };

  StatusTone get tone => switch (this) {
        ParkingSessionStatus.active => StatusTone.success,
        ParkingSessionStatus.overstay => StatusTone.danger,
        ParkingSessionStatus.completed || ParkingSessionStatus.cancelled => StatusTone.neutral,
      };
}

extension ParkingPaymentStatusUi on ParkingPaymentStatus {
  String get label => switch (this) {
        ParkingPaymentStatus.notApplicable => CurrentStrings.value.pkPayNoCharge,
        ParkingPaymentStatus.pending => CurrentStrings.value.pkPayPending,
        ParkingPaymentStatus.paid => CurrentStrings.value.pkPayPaid,
        ParkingPaymentStatus.failed => CurrentStrings.value.pkPayFailed,
        ParkingPaymentStatus.refunded => CurrentStrings.value.pkPayRefunded,
        ParkingPaymentStatus.waived => CurrentStrings.value.pkPayWaived,
      };

  StatusTone get tone => switch (this) {
        ParkingPaymentStatus.notApplicable || ParkingPaymentStatus.waived => StatusTone.neutral,
        ParkingPaymentStatus.pending => StatusTone.warning,
        ParkingPaymentStatus.paid => StatusTone.success,
        ParkingPaymentStatus.failed => StatusTone.danger,
        ParkingPaymentStatus.refunded => StatusTone.info,
      };
}

extension PaymentMethodUi on PaymentMethod {
  String get label => switch (this) {
        PaymentMethod.cash => CurrentStrings.value.pkMethodCash,
        PaymentMethod.upiAtGate => CurrentStrings.value.pkMethodUpiAtGate,
        PaymentMethod.cardAtGate => CurrentStrings.value.pkMethodCardAtGate,
        PaymentMethod.upi => CurrentStrings.value.pkMethodUpi,
        PaymentMethod.bankTransfer => CurrentStrings.value.pkMethodBankTransfer,
        PaymentMethod.online => CurrentStrings.value.pkMethodOnline,
        PaymentMethod.waiver => CurrentStrings.value.pkMethodWaiver,
      };

  IconData get icon => switch (this) {
        PaymentMethod.cash => Icons.payments_rounded,
        PaymentMethod.upiAtGate || PaymentMethod.upi => Icons.qr_code_2_rounded,
        PaymentMethod.cardAtGate => Icons.credit_card_rounded,
        PaymentMethod.bankTransfer => Icons.account_balance_rounded,
        PaymentMethod.online => Icons.language_rounded,
        PaymentMethod.waiver => Icons.money_off_rounded,
      };
}

extension BillingUnitUi on BillingUnit {
  String get label => switch (this) {
        BillingUnit.hourly => CurrentStrings.value.pkPerHour,
        BillingUnit.daily => CurrentStrings.value.pkPerDay,
        BillingUnit.monthly => CurrentStrings.value.pkPerMonth,
      };
}

extension AlertSeverityUi on AlertSeverity {
  StatusTone get tone => switch (this) {
        AlertSeverity.info => StatusTone.info,
        AlertSeverity.warning => StatusTone.warning,
        AlertSeverity.critical => StatusTone.danger,
      };
}

extension ParkingAlertTypeUi on ParkingAlertType {
  IconData get icon => switch (this) {
        ParkingAlertType.permitExpiring => Icons.event_busy_rounded,
        ParkingAlertType.overstay => Icons.timer_off_rounded,
        ParkingAlertType.paymentDue => Icons.payments_rounded,
        ParkingAlertType.requestUpdate => Icons.mark_email_unread_rounded,
        ParkingAlertType.vehicleUpdate => Icons.directions_car_filled_rounded,
        ParkingAlertType.general => Icons.info_outline_rounded,
      };
}

extension VerificationDecisionUi on VerificationDecision {
  String get label => switch (this) {
        VerificationDecision.allowed => CurrentStrings.value.pkDecisionAllowed,
        VerificationDecision.alreadyInside => CurrentStrings.value.pkDecisionAlreadyInside,
        VerificationDecision.needsVisitorApproval => CurrentStrings.value.pkDecisionNeedsApproval,
        VerificationDecision.notRegistered => CurrentStrings.value.pkDecisionNotRegistered,
        VerificationDecision.denied => CurrentStrings.value.pkDecisionDenied,
      };

  StatusTone get tone => switch (this) {
        VerificationDecision.allowed => StatusTone.success,
        VerificationDecision.alreadyInside => StatusTone.info,
        VerificationDecision.needsVisitorApproval => StatusTone.warning,
        VerificationDecision.notRegistered => StatusTone.warning,
        VerificationDecision.denied => StatusTone.danger,
      };

  IconData get icon => switch (this) {
        VerificationDecision.allowed => Icons.verified_user_rounded,
        VerificationDecision.alreadyInside => Icons.local_parking_rounded,
        VerificationDecision.needsVisitorApproval => Icons.how_to_reg_rounded,
        VerificationDecision.notRegistered => Icons.help_outline_rounded,
        VerificationDecision.denied => Icons.gpp_bad_rounded,
      };
}

extension ParkingSlotStatusUi on ParkingSlotStatus {
  String get label => switch (this) {
        ParkingSlotStatus.available => CurrentStrings.value.pkSlotFree,
        ParkingSlotStatus.occupied => CurrentStrings.value.pkSlotOccupied,
        ParkingSlotStatus.reserved => CurrentStrings.value.pkSlotReserved,
        ParkingSlotStatus.blocked => CurrentStrings.value.pkSlotClosed,
      };

  StatusTone get tone => switch (this) {
        ParkingSlotStatus.available => StatusTone.success,
        ParkingSlotStatus.occupied => StatusTone.danger,
        ParkingSlotStatus.reserved => StatusTone.warning,
        ParkingSlotStatus.blocked => StatusTone.neutral,
      };
}
