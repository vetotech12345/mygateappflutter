import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/theme/app_spacing.dart';
import '../../l10n/l10n.dart';
import '../errors/app_exception.dart';
import '../pagination/paged_notifier.dart';
import 'error_view.dart';
import 'loading_view.dart';

/// Infinite-scroll list with pull-to-refresh, skeleton loading, empty and
/// error states.
class PagedListView<T> extends StatelessWidget {
  const PagedListView({
    super.key,
    required this.value,
    required this.itemBuilder,
    required this.onLoadMore,
    required this.onRefresh,
    required this.empty,
    this.padding = AppSpacing.screenPadding,
    this.separator = const SizedBox(height: AppSpacing.md),
  });

  final AsyncValue<PagedState<T>> value;
  final Widget Function(BuildContext context, T item) itemBuilder;
  final VoidCallback onLoadMore;
  final Future<void> Function() onRefresh;
  final Widget empty;
  final EdgeInsetsGeometry padding;
  final Widget separator;

  @override
  Widget build(BuildContext context) {
    return value.when(
      skipLoadingOnRefresh: true,
      skipLoadingOnReload: true,
      loading: () => SkeletonList(padding: padding),
      error: (error, _) => RefreshIndicator(
        onRefresh: onRefresh,
        child: LayoutBuilder(
          builder: (context, constraints) => SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            child: SizedBox(height: constraints.maxHeight, child: ErrorView(error: error, onRetry: onRefresh)),
          ),
        ),
      ),
      data: (state) {
        if (state.items.isEmpty) {
          return RefreshIndicator(
            onRefresh: onRefresh,
            child: LayoutBuilder(
              builder: (context, constraints) => SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                child: SizedBox(height: constraints.maxHeight, child: empty),
              ),
            ),
          );
        }
        final showFooter = state.hasMore || state.isLoadingMore || state.loadMoreError != null;
        return RefreshIndicator(
          onRefresh: onRefresh,
          child: ListView.separated(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: padding,
            itemCount: state.items.length + (showFooter ? 1 : 0),
            separatorBuilder: (_, _) => separator,
            itemBuilder: (context, index) {
              if (index >= state.items.length) {
                return _ListFooter(state: state, onLoadMore: onLoadMore);
              }
              return itemBuilder(context, state.items[index]);
            },
          ),
        );
      },
    );
  }
}

class _ListFooter extends StatelessWidget {
  const _ListFooter({required this.state, required this.onLoadMore});

  final PagedState<Object?> state;
  final VoidCallback onLoadMore;

  @override
  Widget build(BuildContext context) {
    if (state.loadMoreError != null) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
        child: Column(
          children: [
            Text(
              AppException.from(state.loadMoreError!).localizedMessage(context.l10n),
              style: Theme.of(context).textTheme.bodySmall,
              textAlign: TextAlign.center,
            ),
            TextButton(onPressed: onLoadMore, child: Text(context.l10n.loadMore)),
          ],
        ),
      );
    }
    return _LoadMoreTrigger(onVisible: onLoadMore);
  }
}

/// Requests the next page as soon as the footer is built (i.e. scrolled near).
class _LoadMoreTrigger extends StatefulWidget {
  const _LoadMoreTrigger({required this.onVisible});

  final VoidCallback onVisible;

  @override
  State<_LoadMoreTrigger> createState() => _LoadMoreTriggerState();
}

class _LoadMoreTriggerState extends State<_LoadMoreTrigger> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) widget.onVisible();
    });
  }

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: AppSpacing.lg),
      child: Center(
        child: SizedBox.square(
          dimension: AppSizes.iconMd,
          child: CircularProgressIndicator(strokeWidth: AppSizes.progressStroke),
        ),
      ),
    );
  }
}
