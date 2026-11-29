import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/utils/launchers.dart';
import '../../../../core/widgets/app_search_field.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/layout.dart';
import '../../../../core/widgets/quick_action_tile.dart';
import '../../../../core/widgets/status_tone.dart';
import '../../../amenities/application/amenity_providers.dart';
import '../../../billing/application/bill_providers.dart';
import '../../../parking/application/parking_providers.dart';
import '../../../society/application/society_providers.dart';

/// Every resident feature in one place, grouped and searchable.
class ServicesScreen extends ConsumerStatefulWidget {
  const ServicesScreen({super.key});

  @override
  ConsumerState<ServicesScreen> createState() => _ServicesScreenState();
}

class _ServicesScreenState extends ConsumerState<ServicesScreen> {
  String _query = '';

  void _callSecurity() {
    final phone = ref.read(mySocietyProvider).value?.contactPhone;
    if (phone == null) {
      context.showMessage('The society has not published a security number yet.');
      return;
    }
    callNumber(context, phone);
  }

  List<_ServiceGroup> _groups(BuildContext context) {
    String visitorsTab(String tab) => Uri(path: AppRoutes.residentVisitors, queryParameters: {'tab': tab}).toString();
    final parking = ref.watch(parkingAvailableProvider);
    final amenities = ref.watch(amenitiesAvailableProvider);
    final bills = ref.watch(billsAvailableProvider);

    return [
      _ServiceGroup('Visitors & security', [
        _Service('Invite Visitor', Icons.person_add_alt_1_outlined, keywords: 'guest pre-approve pass code',
            onTap: () => context.push(AppRoutes.residentInvite)),
        _Service('Approve Visitors', Icons.how_to_reg_outlined, tone: StatusTone.warning, keywords: 'pending gate request',
            onTap: () => context.go(visitorsTab('pending'))),
        _Service('Visitor History', Icons.history_rounded, tone: StatusTone.neutral, keywords: 'my visitors log',
            onTap: () => context.go(visitorsTab('history'))),
        _Service('Deliveries', Icons.local_shipping_outlined, tone: StatusTone.info, keywords: 'parcel courier food',
            onTap: () => context.push(AppRoutes.residentDeliveries)),
        _Service('Emergency Alerts', Icons.emergency_share_outlined, tone: StatusTone.danger, keywords: 'sos alert help panic',
            onTap: () => context.push(AppRoutes.residentAlerts)),
        _Service('Call Security', Icons.support_agent_rounded, tone: StatusTone.danger, keywords: 'guard phone intercom',
            onTap: _callSecurity),
        _Service('Gate Pass', Icons.inventory_2_outlined, tone: StatusTone.info, keywords: 'material move out shifting furniture repair sell items',
            onTap: () => context.push(AppRoutes.residentGatePasses)),
        _Service('Kid Exit Pass', Icons.child_care_outlined, tone: StatusTone.highlight, keywords: 'child children kids leave alone go out',
            onTap: () => context.push(AppRoutes.residentKidPasses)),
        _Service('Service Visit', Icons.handyman_outlined, tone: StatusTone.info, keywords: 'plumber electrician carpenter repair technician one-time help',
            onTap: () => context.push(AppRoutes.residentServiceVisits)),
      ], showRaiseAlert: true),
      _ServiceGroup('Household', [
        _Service('Domestic Help', Icons.cleaning_services_outlined, tone: StatusTone.highlight, keywords: 'maid cook driver staff attendance',
            onTap: () => context.push(AppRoutes.residentStaff)),
        if (parking)
          _Service('My Vehicles', Icons.directions_car_outlined, keywords: 'car bike registration',
              onTap: () => context.push(AppRoutes.residentVehicles)),
        _Service('My Family', Icons.family_restroom_rounded, tone: StatusTone.info, keywords: 'members household spouse parents kids children',
            onTap: () => context.push(AppRoutes.residentFamily)),
        if (bills)
          _Service('Maintenance Bills', Icons.receipt_long_rounded, tone: StatusTone.warning, keywords: 'bill dues pay payment society charges invoice',
              onTap: () => context.push(AppRoutes.residentBills)),
        _Service('My Pets', Icons.pets_outlined, tone: StatusTone.highlight, keywords: 'dog cat animal vaccination',
            onTap: () => context.push(AppRoutes.residentPets)),
      ]),
      if (parking)
        _ServiceGroup('Parking', [
          _Service('Parking', Icons.local_parking_rounded, tone: StatusTone.success, keywords: 'overview hub',
              onTap: () => context.push(AppRoutes.residentParking)),
          _Service('My Slots', Icons.space_dashboard_outlined, keywords: 'allotted slot',
              onTap: () => context.push(AppRoutes.residentParkingSlots)),
          _Service('Permits', Icons.badge_outlined, keywords: 'parking sticker permit',
              onTap: () => context.push(AppRoutes.residentParkingPermits)),
          _Service('Visitor Parking', Icons.car_rental_outlined, tone: StatusTone.info, keywords: 'guest car book',
              onTap: () => context.push(AppRoutes.residentVisitorParking)),
          _Service('Paid Parking', Icons.payments_outlined, tone: StatusTone.highlight, keywords: 'pay fee',
              onTap: () => context.push(AppRoutes.residentPaidParking)),
          _Service('Parking History', Icons.receipt_long_outlined, tone: StatusTone.neutral, keywords: 'sessions log',
              onTap: () => context.push(AppRoutes.residentParkingHistory)),
        ]),
      _ServiceGroup('Community', [
        _Service('Notices', Icons.campaign_outlined, tone: StatusTone.success, keywords: 'announcement circular',
            onTap: () => context.push(AppRoutes.residentNotices)),
        _Service('Complaints', Icons.build_circle_outlined, tone: StatusTone.danger, keywords: 'helpdesk issue maintenance ticket',
            onTap: () => context.push(AppRoutes.residentComplaints)),
        _Service('Society Info', Icons.apartment_rounded, keywords: 'address office contact towers',
            onTap: () => context.push(AppRoutes.residentSociety)),
        if (amenities)
          _Service('Amenities', Icons.event_available_outlined, tone: StatusTone.success, keywords: 'book clubhouse pool gym court hall facility slot',
              onTap: () => context.push(AppRoutes.residentAmenities)),
        _Service('Polls', Icons.poll_outlined, keywords: 'vote survey opinion',
            onTap: () => context.push(AppRoutes.residentPolls)),
        _Service('Events', Icons.event_outlined, tone: StatusTone.highlight, keywords: 'festival meeting celebration rsvp',
            onTap: () => context.push(AppRoutes.residentEvents)),
        _Service('Directory', Icons.contacts_outlined, tone: StatusTone.info, keywords: 'residents committee neighbours phone numbers emergency',
            onTap: () => context.push(AppRoutes.residentDirectory)),
      ]),
      _ServiceGroup('Account', [
        _Service('My Profile', Icons.account_circle_outlined, tone: StatusTone.neutral, keywords: 'me name flat',
            onTap: () => context.go(AppRoutes.residentProfile)),
        _Service('Activity', Icons.timeline_rounded, tone: StatusTone.neutral, keywords: 'recent history feed',
            onTap: () => context.go(AppRoutes.residentActivity)),
        _Service('Notification Settings', Icons.notifications_active_outlined, tone: StatusTone.neutral, keywords: 'alerts push',
            onTap: () => context.push(AppRoutes.notificationSettings)),
        _Service('Help & Support', Icons.help_outline_rounded, tone: StatusTone.neutral, keywords: 'faq contact feedback question',
            onTap: () => context.push(AppRoutes.residentHelp)),
      ]),
    ];
  }

  @override
  Widget build(BuildContext context) {
    // Loads the security number up front so "Call Security" works on tap.
    ref.watch(mySocietyProvider);
    final query = _query.trim().toLowerCase();
    final groups = [
      for (final group in _groups(context))
        if (query.isEmpty)
          group
        else
          group.where((s) => s.matches(query)),
    ].where((g) => g.services.isNotEmpty).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('All services')),
      body: ContentContainer(
        child: ListView(
          padding: AppSpacing.screenPadding,
          children: [
            AppSearchField(
              key: const ValueKey('services-search'),
              hint: 'What do you need?',
              debounce: Duration.zero,
              onChanged: (value) => setState(() => _query = value),
            ),
            Gaps.xl,
            if (groups.isEmpty)
              EmptyState(
                icon: Icons.search_off_rounded,
                title: 'No services match "${_query.trim()}"',
                message: 'Try another word, like visitor, parking or complaint.',
                compact: true,
              )
            else
              for (final group in groups) ...[
                _GroupHeader(group: group, showRaiseAlert: group.showRaiseAlert && query.isEmpty),
                _GroupGrid(group: group),
                Gaps.xl,
              ],
          ],
        ),
      ),
    );
  }
}

class _Service {
  const _Service(this.label, this.icon, {required this.onTap, this.tone = StatusTone.primary, this.keywords = ''});

  final String label;
  final IconData icon;
  final StatusTone tone;
  final String keywords;
  final VoidCallback onTap;

  bool matches(String query) => label.toLowerCase().contains(query) || keywords.contains(query);
}

class _ServiceGroup {
  const _ServiceGroup(this.title, this.services, {this.showRaiseAlert = false});

  final String title;
  final List<_Service> services;
  final bool showRaiseAlert;

  _ServiceGroup where(bool Function(_Service service) test) =>
      _ServiceGroup(title, services.where(test).toList(), showRaiseAlert: showRaiseAlert);
}

class _GroupHeader extends StatelessWidget {
  const _GroupHeader({required this.group, required this.showRaiseAlert});

  final _ServiceGroup group;
  final bool showRaiseAlert;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Row(
        children: [
          Expanded(child: Semantics(header: true, child: Text(group.title, style: theme.textTheme.titleMedium))),
          if (showRaiseAlert)
            OutlinedButton.icon(
              key: const ValueKey('services-raise-alert'),
              style: OutlinedButton.styleFrom(foregroundColor: scheme.error, side: BorderSide(color: scheme.error)),
              onPressed: () => context.push(AppRoutes.residentNewAlert),
              icon: const Icon(Icons.emergency_share_rounded, size: AppSizes.iconSm),
              label: const Text('Raise alert'),
            ),
        ],
      ),
    );
  }
}

class _GroupGrid extends StatelessWidget {
  const _GroupGrid({required this.group});

  final _ServiceGroup group;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.md, horizontal: AppSpacing.xs),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final columns = constraints.maxWidth > 520 ? 6 : 4;
            final width = constraints.maxWidth / columns;
            return Wrap(
              runSpacing: AppSpacing.sm,
              children: [
                for (final service in group.services)
                  SizedBox(
                    width: width,
                    child: QuickActionTile(
                      key: ValueKey('service-${service.label}'),
                      icon: service.icon,
                      label: service.label,
                      tone: service.tone,
                      onTap: service.onTap,
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}
