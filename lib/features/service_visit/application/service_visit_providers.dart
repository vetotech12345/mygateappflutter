import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/pagination/paged_notifier.dart';
import '../../../shared/models/paginated.dart';
import '../../../shared/services/live_refresh.dart';
import '../../auth/application/auth_providers.dart';
import '../../visitors/application/visitor_providers.dart';
import '../../visitors/domain/visitor.dart';
import '../../visitors/domain/visitor_repository.dart';
import '../domain/service_category.dart';

/// Service visitors of the resident's flats in one [VisitorScope].
class ServiceVisitListNotifier extends PagedNotifier<Visitor> {
  ServiceVisitListNotifier(this.scope);

  final VisitorScope scope;

  @override
  Future<PagedState<Visitor>> build() {
    ref.watch(liveRefreshProvider);
    ref.watch(sessionKeyProvider);
    return super.build();
  }

  @override
  Future<Paginated<Visitor>> fetchPage(int page, int pageSize) => ref.read(visitorRepositoryProvider).getVisitors(
        VisitorQuery(scope: scope, typeCode: serviceVisitorType, page: page, size: pageSize),
      );
}

final serviceVisitListProvider =
    AsyncNotifierProvider.autoDispose.family<ServiceVisitListNotifier, PagedState<Visitor>, VisitorScope>(
  ServiceVisitListNotifier.new,
);
