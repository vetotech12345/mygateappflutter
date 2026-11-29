import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/app_search_field.dart';
import '../../../../core/widgets/choice_chip_bar.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/paged_list_view.dart';
import '../../../../l10n/l10n.dart';
import '../../../deliveries/application/delivery_providers.dart';
import '../../../deliveries/domain/delivery.dart';
import '../../../deliveries/presentation/widgets/delivery_card.dart';
import '../../../domestic_help/application/domestic_help_providers.dart';
import '../../../domestic_help/domain/domestic_staff.dart';
import '../../../domestic_help/presentation/widgets/staff_widgets.dart';
import '../../../visitors/application/visitor_providers.dart';
import '../../../visitors/domain/visitor.dart';
import '../../../visitors/domain/visitor_repository.dart';
import '../../../visitors/presentation/widgets/visitor_card.dart';

enum _HistoryKind { visitors, deliveries, staff }

enum _Range { today, week, all }

/// Guard: entry history for visitors, deliveries and staff attendance.
class GuardHistoryScreen extends ConsumerStatefulWidget {
  const GuardHistoryScreen({super.key});

  @override
  ConsumerState<GuardHistoryScreen> createState() => _GuardHistoryScreenState();
}

class _GuardHistoryScreenState extends ConsumerState<GuardHistoryScreen> {
  _HistoryKind _kind = _HistoryKind.visitors;
  _Range _range = _Range.today;
  String _search = '';

  DateTime? get _from {
    final today = Formatters.startOfDay(DateTime.now());
    return switch (_range) {
      _Range.today => today,
      _Range.week => today.subtract(const Duration(days: 6)),
      _Range.all => null,
    };
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.entryHistoryTitle)),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.only(top: AppSpacing.sm),
            child: ChoiceChipBar<_HistoryKind>(
              large: true,
              padding: AppSpacing.screenHorizontal,
              options: [
                ChipOption(value: _HistoryKind.visitors, label: context.l10n.historyVisitors, icon: Icons.people_outline_rounded),
                ChipOption(value: _HistoryKind.deliveries, label: context.l10n.historyDeliveries, icon: Icons.local_shipping_outlined),
                ChipOption(value: _HistoryKind.staff, label: context.l10n.historyStaff, icon: Icons.cleaning_services_outlined),
              ],
              selected: _kind,
              onSelected: (value) => setState(() => _kind = value),
            ),
          ),
          if (_kind != _HistoryKind.staff)
            Padding(
              padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.md, AppSpacing.lg, 0),
              child: AppSearchField(
                key: ValueKey(_kind),
                hint: _kind == _HistoryKind.visitors ? context.l10n.searchVisitorsHint : context.l10n.searchDeliveriesHint,
                onChanged: (value) => setState(() => _search = value),
              ),
            ),
          Padding(
            padding: const EdgeInsets.only(top: AppSpacing.md),
            child: ChoiceChipBar<_Range>(
              padding: AppSpacing.screenHorizontal,
              options: [
                ChipOption(value: _Range.today, label: context.l10n.rangeToday),
                ChipOption(value: _Range.week, label: context.l10n.rangeWeek),
                ChipOption(value: _Range.all, label: context.l10n.rangeAll),
              ],
              selected: _range,
              onSelected: (value) => setState(() => _range = value),
            ),
          ),
          Expanded(
            child: switch (_kind) {
              _HistoryKind.visitors => _VisitorHistory(search: _search, from: _from),
              _HistoryKind.deliveries => _DeliveryHistory(search: _search, from: _from),
              _HistoryKind.staff => _StaffHistory(from: _from),
            },
          ),
        ],
      ),
    );
  }
}

class _VisitorHistory extends ConsumerWidget {
  const _VisitorHistory({required this.search, required this.from});

  final String search;
  final DateTime? from;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final args = (scope: VisitorScope.history, search: search, status: null, from: from);
    final value = ref.watch(visitorListProvider(args));
    final notifier = ref.read(visitorListProvider(args).notifier);
    return PagedListView<Visitor>(
      value: value,
      onLoadMore: notifier.loadMore,
      onRefresh: notifier.refresh,
      empty: EmptyState(icon: Icons.people_outline_rounded, title: context.l10n.noVisitorEntries, message: context.l10n.tryLongerRange),
      itemBuilder: (context, visitor) => VisitorCard(
        visitor: visitor,
        onTap: () => context.push(AppRoutes.guardVisitor(visitor.id)),
      ),
    );
  }
}

class _DeliveryHistory extends ConsumerWidget {
  const _DeliveryHistory({required this.search, required this.from});

  final String search;
  final DateTime? from;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final args = (scope: DeliveryScope.history, search: search, from: from);
    final value = ref.watch(deliveryListProvider(args));
    final notifier = ref.read(deliveryListProvider(args).notifier);
    return PagedListView<Delivery>(
      value: value,
      onLoadMore: notifier.loadMore,
      onRefresh: notifier.refresh,
      empty: EmptyState(icon: Icons.local_shipping_outlined, title: context.l10n.noDeliveryEntries, message: context.l10n.tryLongerRange),
      itemBuilder: (context, delivery) => DeliveryCard(
        delivery: delivery,
        onTap: () => context.push(AppRoutes.guardDelivery(delivery.id)),
        actions: DeliveryGateAction.appliesTo(delivery) ? DeliveryGateAction(delivery: delivery) : null,
      ),
    );
  }
}

class _StaffHistory extends ConsumerWidget {
  const _StaffHistory({required this.from});

  final DateTime? from;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final args = (staffId: null, from: from);
    final value = ref.watch(attendanceProvider(args));
    final notifier = ref.read(attendanceProvider(args).notifier);
    return PagedListView<AttendanceRecord>(
      value: value,
      onLoadMore: notifier.loadMore,
      onRefresh: notifier.refresh,
      separator: const Divider(),
      empty: EmptyState(icon: Icons.cleaning_services_outlined, title: context.l10n.noStaffAttendance, message: context.l10n.tryLongerRange),
      itemBuilder: (context, record) => InkWell(
        onTap: () => context.push(AppRoutes.guardStaffMember(record.staffId)),
        child: AttendanceTile(record: record, showName: true),
      ),
    );
  }
}
