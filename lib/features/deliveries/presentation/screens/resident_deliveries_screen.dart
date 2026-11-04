import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/paged_list_view.dart';
import '../../../../core/widgets/status_tone.dart';
import '../../application/delivery_providers.dart';
import '../../domain/delivery.dart';
import '../widgets/delivery_card.dart';

class ResidentDeliveriesScreen extends StatelessWidget {
  const ResidentDeliveriesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Deliveries'),
          bottom: const TabBar(tabs: [Tab(text: 'Waiting'), Tab(text: 'All deliveries')]),
        ),
        body: const TabBarView(
          children: [
            _DeliveryList(scope: DeliveryScope.pending),
            _DeliveryList(scope: DeliveryScope.history),
          ],
        ),
      ),
    );
  }
}

class _DeliveryList extends ConsumerWidget {
  const _DeliveryList({required this.scope});

  final DeliveryScope scope;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final args = (scope: scope, search: '', from: null);
    final value = ref.watch(deliveryListProvider(args));
    final notifier = ref.read(deliveryListProvider(args).notifier);
    return PagedListView<Delivery>(
      value: value,
      onLoadMore: notifier.loadMore,
      onRefresh: notifier.refresh,
      empty: scope == DeliveryScope.pending
          ? const EmptyState(
              icon: Icons.inventory_2_outlined,
              title: 'No deliveries waiting',
              message: "You'll be asked here when a delivery needs your approval.",
              tone: StatusTone.success,
            )
          : const EmptyState(icon: Icons.local_shipping_outlined, title: 'No deliveries yet'),
      itemBuilder: (context, delivery) => DeliveryCard(
        delivery: delivery,
        onTap: () => context.push(AppRoutes.residentDelivery(delivery.id)),
        actions: delivery.status == DeliveryStatus.pending ? DeliveryDecisionButtons(delivery: delivery) : null,
      ),
    );
  }
}
