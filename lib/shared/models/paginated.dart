import 'package:flutter/foundation.dart';

import '../../core/utils/json_reader.dart';

/// One page of results. Mirrors Spring Data's `Page` JSON.
@immutable
class Paginated<T> {
  const Paginated({required this.items, required this.page, required this.hasMore, this.totalItems});

  const Paginated.empty()
      : items = const [],
        page = 0,
        hasMore = false,
        totalItems = 0;

  /// `{ "content": [...], "number": 0, "size": 20, "totalElements": 42, "last": false }`
  factory Paginated.fromSpringPage(Map<String, dynamic> json, T Function(Map<String, dynamic>) mapItem) {
    final items = json.objectList('content').map(mapItem).toList();
    final page = json.optInt('number') ?? json.optInt('page') ?? 0;
    final totalPages = json.optInt('totalPages');
    final last = json['last'];
    final hasMore = last is bool ? !last : (totalPages != null && page + 1 < totalPages);
    return Paginated(items: items, page: page, hasMore: hasMore, totalItems: json.optInt('totalElements'));
  }

  /// Slices an in-memory list (used by mock repositories).
  factory Paginated.slice(List<T> all, {required int page, required int pageSize}) {
    final start = page * pageSize;
    if (start >= all.length) {
      return Paginated(items: const [], page: page, hasMore: false, totalItems: all.length);
    }
    final end = (start + pageSize).clamp(0, all.length);
    return Paginated(
      items: all.sublist(start, end),
      page: page,
      hasMore: end < all.length,
      totalItems: all.length,
    );
  }

  final List<T> items;
  final int page;
  final bool hasMore;
  final int? totalItems;
}

/// Query shared by list endpoints.
@immutable
class PageRequest {
  const PageRequest({this.page = 0, this.size = 20});

  final int page;
  final int size;

  Map<String, dynamic> toQuery() => {'page': page, 'size': size};
}
