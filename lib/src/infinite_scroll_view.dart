import "dart:math";

import "package:flutter/material.dart";

import "default_states.dart";
import "infinite_list_controller.dart";

/// Builds one item. [index] is the position of [item] in the loaded items.
typedef InfiniteItemBuilder<T> =
    Widget Function(BuildContext context, T item, int index);

/// Builds a state that offers a way to try again.
typedef InfiniteErrorBuilder =
    Widget Function(BuildContext context, Object error, VoidCallback retry);

/// Builds the sliver that lays out the loaded items.
typedef ItemsSliverBuilder =
    Widget Function(
      int itemCount,
      NullableIndexedWidgetBuilder itemBuilder,
      ChildIndexGetter? findItemIndex,
    );

/// Shared engine of [InfiniteListView] and [InfiniteGridView]: owns the
/// controller, triggers page loads and lays out items and states as slivers.
class InfiniteScrollView<T> extends StatefulWidget {
  const InfiniteScrollView({
    super.key,
    required this.itemBuilder,
    required this.itemsSliverBuilder,
    this.fetchPage,
    this.controller,
    this.pageSize,
    this.onError,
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
  }) : assert(
         (fetchPage == null) != (controller == null),
         "Provide either fetchPage or controller.",
       ),
       assert(
         controller == null || (pageSize == null && onError == null),
         "pageSize and onError belong on the controller you pass in.",
       );

  final InfiniteItemBuilder<T> itemBuilder;
  final ItemsSliverBuilder itemsSliverBuilder;
  final FetchPage<T>? fetchPage;
  final InfiniteListController<T>? controller;
  final int? pageSize;
  final PageErrorCallback? onError;
  final WidgetBuilder? loadingBuilder;
  final WidgetBuilder? emptyBuilder;
  final InfiniteErrorBuilder? errorBuilder;
  final WidgetBuilder? pageLoadingBuilder;
  final InfiniteErrorBuilder? pageErrorBuilder;
  final WidgetBuilder? endBuilder;
  final Widget? header;
  final Object Function(T item)? itemKey;
  final int nextPageThreshold;
  final bool pullToRefresh;
  final ScrollController? scrollController;
  final Axis scrollDirection;
  final bool reverse;
  final EdgeInsetsGeometry? padding;
  final ScrollPhysics? physics;
  final bool shrinkWrap;

  @override
  State<InfiniteScrollView<T>> createState() => _InfiniteScrollViewState<T>();
}

class _InfiniteScrollViewState<T> extends State<InfiniteScrollView<T>> {
  late InfiniteListController<T> _controller;
  late bool _ownsController;
  bool _isLoadScheduled = false;

  @override
  void initState() {
    super.initState();
    _attachController();
  }

  @override
  void didUpdateWidget(InfiniteScrollView<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      _disposeOwnedController();
      _attachController();
    }
  }

  @override
  void dispose() {
    _disposeOwnedController();
    super.dispose();
  }

  void _attachController() {
    _ownsController = widget.controller == null;
    _controller =
        widget.controller ??
        InfiniteListController<T>(
          fetchPage: (page) => widget.fetchPage!(page),
          pageSize: widget.pageSize,
          onError: (error, stackTrace) =>
              widget.onError?.call(error, stackTrace),
        );
    if (_controller.items.isEmpty) _scheduleLoad();
  }

  void _disposeOwnedController() {
    if (_ownsController) _controller.dispose();
  }

  void _scheduleLoad() {
    if (_isLoadScheduled) return;
    _isLoadScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _isLoadScheduled = false;
      if (mounted) _controller.loadNextPage();
    });
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _controller,
      builder: (context, _) => _buildScrollable(),
    );
  }

  Widget _buildScrollable() {
    final scrollView = CustomScrollView(
      controller: widget.scrollController,
      scrollDirection: widget.scrollDirection,
      reverse: widget.reverse,
      shrinkWrap: widget.shrinkWrap,
      physics: widget.physics ?? _defaultPhysics,
      slivers: [_buildPaddedSlivers()],
    );
    if (!widget.pullToRefresh) return scrollView;
    return RefreshIndicator(onRefresh: _controller.refresh, child: scrollView);
  }

  ScrollPhysics? get _defaultPhysics {
    return widget.pullToRefresh ? const AlwaysScrollableScrollPhysics() : null;
  }

  Widget _buildPaddedSlivers() {
    return SliverPadding(
      padding: widget.padding ?? EdgeInsets.zero,
      sliver: SliverMainAxisGroup(
        slivers: [
          if (widget.header != null) SliverToBoxAdapter(child: widget.header),
          _buildBody(),
          SliverToBoxAdapter(child: _buildFooter()),
        ],
      ),
    );
  }

  Widget _buildBody() {
    if (_controller.items.isNotEmpty) return _buildItems();
    if (_controller.hasError) {
      return _buildFullState(
        _buildError(widget.errorBuilder, "Something went wrong."),
      );
    }
    if (_controller.hasMore) {
      return _buildFullState(
        widget.loadingBuilder?.call(context) ?? const DefaultLoading(),
      );
    }
    return _buildFullState(
      widget.emptyBuilder?.call(context) ?? const DefaultEmpty(),
    );
  }

  Widget _buildFullState(Widget child) {
    return SliverFillRemaining(hasScrollBody: false, child: child);
  }

  Widget _buildItems() {
    final items = _controller.items;
    Map<Object, int>? indexByKey;
    int? findItemIndex(Key key) {
      indexByKey ??= {
        for (var i = 0; i < items.length; i++) widget.itemKey!(items[i]): i,
      };
      return indexByKey![(key as ValueKey).value];
    }

    return widget.itemsSliverBuilder(
      items.length,
      (context, index) => _buildItem(context, index),
      widget.itemKey == null ? null : findItemIndex,
    );
  }

  Widget _buildItem(BuildContext context, int index) {
    _loadNextPageWhenNearEnd(index);
    final item = _controller.items[index];
    final child = widget.itemBuilder(context, item, index);
    final itemKey = widget.itemKey;
    if (itemKey == null) return child;
    return KeyedSubtree(key: ValueKey(itemKey(item)), child: child);
  }

  void _loadNextPageWhenNearEnd(int index) {
    final firstTriggerIndex = max(
      0,
      _controller.items.length - widget.nextPageThreshold,
    );
    if (index >= firstTriggerIndex && _controller.canLoadMore) _scheduleLoad();
  }

  Widget _buildFooter() {
    if (_controller.items.isEmpty) return const SizedBox.shrink();
    if (_controller.hasError) {
      return _buildError(widget.pageErrorBuilder, "Could not load more.");
    }
    if (_controller.hasMore) {
      return widget.pageLoadingBuilder?.call(context) ??
          const DefaultPageLoading();
    }
    return widget.endBuilder?.call(context) ?? const SizedBox.shrink();
  }

  Widget _buildError(InfiniteErrorBuilder? builder, String defaultMessage) {
    final error = _controller.error!;
    if (builder != null) return builder(context, error, _controller.retry);
    return DefaultError(message: defaultMessage, onRetry: _controller.retry);
  }
}
