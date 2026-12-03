import "package:flutter/material.dart";

import "infinite_list_controller.dart";
import "infinite_scroll_view.dart";

/// A scrolling list that loads its items page by page as the user scrolls.
///
/// Give it a [fetchPage] function and an [itemBuilder]:
///
/// ```dart
/// InfiniteListView<Post>(
///   fetchPage: (page) => api.fetchPosts(page: page),
///   itemBuilder: (context, post, index) => ListTile(title: Text(post.title)),
/// )
/// ```
///
/// Loading, empty, error, retry and pull to refresh work out of the box. Every
/// state can be replaced with its own builder. Pass a [controller] instead of
/// [fetchPage] to refresh, reset or edit the list from outside.
class InfiniteListView<T> extends StatelessWidget {
  /// Creates an infinite list. Provide either [fetchPage] or [controller].
  const InfiniteListView({
    super.key,
    required this.itemBuilder,
    this.fetchPage,
    this.controller,
    this.pageSize,
    this.onError,
    this.separatorBuilder,
    this.loadingBuilder,
    this.emptyBuilder,
    this.errorBuilder,
    this.pageLoadingBuilder,
    this.pageErrorBuilder,
    this.endBuilder,
    this.header,
    this.itemKey,
    this.nextPageThreshold = 5,
    this.pullToRefresh = true,
    this.scrollController,
    this.scrollDirection = Axis.vertical,
    this.reverse = false,
    this.padding,
    this.physics,
    this.shrinkWrap = false,
  });

  /// Builds the widget for one item.
  final InfiniteItemBuilder<T> itemBuilder;

  /// Loads one page of items. [page] starts at 1. An empty list ends the list.
  /// Throw to show the error state. Not used when [controller] is given.
  final FetchPage<T>? fetchPage;

  /// Controls the list from outside. Create it, keep it in a [State] and
  /// dispose it yourself.
  final InfiniteListController<T>? controller;

  /// Items per page. A shorter page ends the list without an extra request.
  /// Only used with [fetchPage].
  final int? pageSize;

  /// Called whenever loading a page fails, for logging or analytics.
  /// Only used with [fetchPage].
  final PageErrorCallback? onError;

  /// Builds a widget between items.
  final IndexedWidgetBuilder? separatorBuilder;

  /// Replaces the spinner shown while the first page loads.
  final WidgetBuilder? loadingBuilder;

  /// Replaces the message shown when there are no items.
  final WidgetBuilder? emptyBuilder;

  /// Replaces the full screen error shown when the first page fails.
  final InfiniteErrorBuilder? errorBuilder;

  /// Replaces the spinner shown below the items while the next page loads.
  final WidgetBuilder? pageLoadingBuilder;

  /// Replaces the inline error shown below the items when a page fails.
  final InfiniteErrorBuilder? pageErrorBuilder;

  /// Shown below the last item once every page is loaded. Nothing by default.
  final WidgetBuilder? endBuilder;

  /// Shown above the items and in the empty, loading and error states.
  final Widget? header;

  /// Returns a stable id for an item, so state is kept when items move.
  final Object Function(T item)? itemKey;

  /// How many items before the end the next page starts loading.
  final int nextPageThreshold;

  /// Whether pulling down reloads the list.
  final bool pullToRefresh;

  /// Controls the scroll position, for example to scroll to top.
  final ScrollController? scrollController;

  /// The scroll axis.
  final Axis scrollDirection;

  /// Whether the list starts from the end, as in a chat.
  final bool reverse;

  /// Padding around the content.
  final EdgeInsetsGeometry? padding;

  /// Scroll physics. Defaults to always scrollable so pull to refresh works.
  final ScrollPhysics? physics;

  /// Sizes the list to its content. Slower on long lists, avoid when possible.
  final bool shrinkWrap;

  @override
  Widget build(BuildContext context) {
    return InfiniteScrollView<T>(
      itemBuilder: itemBuilder,
      itemsSliverBuilder: _buildItemsSliver,
      fetchPage: fetchPage,
      controller: controller,
      pageSize: pageSize,
      onError: onError,
      loadingBuilder: loadingBuilder,
      emptyBuilder: emptyBuilder,
      errorBuilder: errorBuilder,
      pageLoadingBuilder: pageLoadingBuilder,
      pageErrorBuilder: pageErrorBuilder,
      endBuilder: endBuilder,
      header: header,
      itemKey: itemKey,
      nextPageThreshold: nextPageThreshold,
      pullToRefresh: pullToRefresh,
      scrollController: scrollController,
      scrollDirection: scrollDirection,
      reverse: reverse,
      padding: padding,
      physics: physics,
      shrinkWrap: shrinkWrap,
    );
  }

  Widget _buildItemsSliver(
    int itemCount,
    NullableIndexedWidgetBuilder itemBuilder,
    ChildIndexGetter? findItemIndex,
  ) {
    final separatorBuilder = this.separatorBuilder;
    if (separatorBuilder == null) {
      return SliverList.builder(
        itemCount: itemCount,
        itemBuilder: itemBuilder,
        findChildIndexCallback: findItemIndex,
      );
    }
    return SliverList.separated(
      itemCount: itemCount,
      itemBuilder: itemBuilder,
      separatorBuilder: separatorBuilder,
      findItemIndexCallback: findItemIndex,
    );
  }
}
