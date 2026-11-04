import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../shared/models/paginated.dart';
import '../constants/app_constants.dart';

@immutable
class PagedState<T> {
  const PagedState({
    this.items = const [],
    this.page = 0,
    this.hasMore = false,
    this.isLoadingMore = false,
    this.loadMoreError,
  });

  final List<T> items;
  final int page;
  final bool hasMore;
  final bool isLoadingMore;
  final Object? loadMoreError;

  PagedState<T> copyWith({
    List<T>? items,
    int? page,
    bool? hasMore,
    bool? isLoadingMore,
    Object? loadMoreError,
    bool clearError = false,
  }) {
    return PagedState<T>(
      items: items ?? this.items,
      page: page ?? this.page,
      hasMore: hasMore ?? this.hasMore,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      loadMoreError: clearError ? null : (loadMoreError ?? this.loadMoreError),
    );
  }
}

/// Base class for infinite-scroll lists backed by a paginated endpoint.
abstract class PagedNotifier<T> extends AsyncNotifier<PagedState<T>> {
  int get pageSize => AppConstants.defaultPageSize;

  /// Fetches one page. Called with `page = 0` on (re)build.
  Future<Paginated<T>> fetchPage(int page, int pageSize);

  @override
  Future<PagedState<T>> build() async {
    final first = await fetchPage(0, pageSize);
    return PagedState<T>(items: first.items, page: 0, hasMore: first.hasMore);
  }

  Future<void> loadMore() async {
    final current = state.value;
    if (current == null || !current.hasMore || current.isLoadingMore || state.isLoading) return;
    state = AsyncData(current.copyWith(isLoadingMore: true, clearError: true));
    try {
      final next = await fetchPage(current.page + 1, pageSize);
      if (!ref.mounted) return;
      state = AsyncData(current.copyWith(
        items: [...current.items, ...next.items],
        page: next.page,
        hasMore: next.hasMore,
        isLoadingMore: false,
        clearError: true,
      ));
    } catch (error) {
      if (!ref.mounted) return;
      state = AsyncData(current.copyWith(isLoadingMore: false, loadMoreError: error));
    }
  }

  /// Reloads from the first page. Errors are reflected in [state].
  Future<void> refresh() async {
    ref.invalidateSelf();
    try {
      await future;
    } catch (_) {
      // Surfaced through state.
    }
  }

  /// Replaces matching items in place after a successful action.
  void replaceWhere(bool Function(T item) test, T replacement) {
    final current = state.value;
    if (current == null) return;
    state = AsyncData(current.copyWith(items: [for (final item in current.items) test(item) ? replacement : item]));
  }

  void removeWhere(bool Function(T item) test) {
    final current = state.value;
    if (current == null) return;
    state = AsyncData(current.copyWith(items: current.items.where((item) => !test(item)).toList()));
  }
}
