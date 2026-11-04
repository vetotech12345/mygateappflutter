import 'package:flutter/foundation.dart';

import '../../../core/utils/json_reader.dart';
import '../../models/lookup_item.dart';
import '../../models/society_refs.dart';

/// Configurable categories and rules served by the backend
/// (`GET /api/v1/config/lookups`). [ReferenceData.defaults] is used when the
/// endpoint is unavailable.
@immutable
class ReferenceData {
  const ReferenceData({
    required this.visitorTypes,
    required this.deliveryCategories,
    required this.staffCategories,
    required this.complaintCategories,
    required this.noticeCategories,
    required this.visitPurposes,
    required this.deliveryCompanies,
    required this.maxInviteValidity,
    required this.approvalTimeout,
  });

  factory ReferenceData.defaults() => const ReferenceData(
        visitorTypes: [
          LookupItem(code: 'GUEST', label: 'Guest'),
          LookupItem(code: 'FAMILY', label: 'Family'),
          LookupItem(code: 'SERVICE', label: 'Service'),
          LookupItem(code: 'CAB', label: 'Cab'),
          LookupItem(code: 'OTHER', label: 'Other'),
        ],
        deliveryCategories: [
          LookupItem(code: 'FOOD', label: 'Food', requiresApproval: true),
          LookupItem(code: 'GROCERY', label: 'Grocery', requiresApproval: true),
          LookupItem(code: 'COURIER', label: 'Courier', requiresApproval: false),
          LookupItem(code: 'ECOMMERCE', label: 'E-commerce', requiresApproval: false),
          LookupItem(code: 'OTHER', label: 'Other', requiresApproval: true),
        ],
        staffCategories: [
          LookupItem(code: 'MAID', label: 'Maid'),
          LookupItem(code: 'DRIVER', label: 'Driver'),
          LookupItem(code: 'COOK', label: 'Cook'),
          LookupItem(code: 'CLEANER', label: 'Cleaner'),
          LookupItem(code: 'OTHER', label: 'Other'),
        ],
        complaintCategories: [
          LookupItem(code: 'PLUMBING', label: 'Plumbing'),
          LookupItem(code: 'ELECTRICAL', label: 'Electrical'),
          LookupItem(code: 'LIFT', label: 'Lift'),
          LookupItem(code: 'SECURITY', label: 'Security'),
          LookupItem(code: 'HOUSEKEEPING', label: 'Housekeeping'),
          LookupItem(code: 'PARKING', label: 'Parking'),
          LookupItem(code: 'AMENITIES', label: 'Amenities'),
          LookupItem(code: 'OTHER', label: 'Other'),
        ],
        noticeCategories: [
          LookupItem(code: 'GENERAL', label: 'General'),
          LookupItem(code: 'MAINTENANCE', label: 'Maintenance'),
          LookupItem(code: 'EVENT', label: 'Events'),
          LookupItem(code: 'FINANCE', label: 'Finance'),
          LookupItem(code: 'SAFETY', label: 'Safety'),
        ],
        visitPurposes: ['Personal visit', 'Delivery', 'Repair / service', 'Cab pickup', 'Meeting'],
        deliveryCompanies: ['QuickBite', 'FreshCart', 'ParcelGo', 'ShopKart', 'DailyBasket'],
        maxInviteValidity: Duration(days: 7),
        approvalTimeout: Duration(minutes: 3),
      );

  factory ReferenceData.fromJson(Map<String, dynamic> json) {
    final defaults = ReferenceData.defaults();
    List<LookupItem> items(String key, List<LookupItem> fallback) {
      final list = json.objectList(key).map(LookupItem.fromJson).toList();
      return list.isEmpty ? fallback : list;
    }

    final purposes = json.stringList('visitPurposes');
    final companies = json.stringList('deliveryCompanies');
    return ReferenceData(
      visitorTypes: items('visitorTypes', defaults.visitorTypes),
      deliveryCategories: items('deliveryCategories', defaults.deliveryCategories),
      staffCategories: items('staffCategories', defaults.staffCategories),
      complaintCategories: items('complaintCategories', defaults.complaintCategories),
      noticeCategories: items('noticeCategories', defaults.noticeCategories),
      visitPurposes: purposes.isEmpty ? defaults.visitPurposes : purposes,
      deliveryCompanies: companies.isEmpty ? defaults.deliveryCompanies : companies,
      maxInviteValidity: Duration(hours: json.intOr('maxInviteValidityHours', defaults.maxInviteValidity.inHours)),
      approvalTimeout: Duration(seconds: json.intOr('approvalTimeoutSeconds', defaults.approvalTimeout.inSeconds)),
    );
  }

  final List<LookupItem> visitorTypes;
  final List<LookupItem> deliveryCategories;
  final List<LookupItem> staffCategories;
  final List<LookupItem> complaintCategories;
  final List<LookupItem> noticeCategories;
  final List<String> visitPurposes;
  final List<String> deliveryCompanies;

  /// Longest allowed window for a visitor invitation.
  final Duration maxInviteValidity;

  /// After this long without a resident response the guard sees a timeout hint.
  final Duration approvalTimeout;
}

abstract interface class ReferenceDataRepository {
  Future<ReferenceData> getReferenceData();

  /// Flats in the caller's society (used by guards to pick a destination).
  Future<List<FlatRef>> getSocietyFlats();
}
