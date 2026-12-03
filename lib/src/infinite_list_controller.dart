import "dart:collection";

import "package:flutter/foundation.dart";

/// Loads one page of items. [page] starts at 1 and increases by one after
/// each successful load.
typedef FetchPage<T> = Future<List<T>> Function(int page);

/// Called when a page fails to load.
typedef PageErrorCallback = void Function(Object error, StackTrace stackTrace);

/// Loads pages one at a time and holds the items loaded so far.
///
/// [InfiniteListView] and [InfiniteGridView] create one for you. Create your
/// own when you need to refresh, reset, or change the items from outside the
/// widget, or when the next page depends on the last item (cursor paging):
///
/// ```dart
/// late final controller = InfiniteListController<Post>(
///   fetchPage: (_) => api.posts(after: controller.items.lastOrNull?.id),
/// );
/// ```
///
/// The controller loads at most one page at a time. A page that returns fewer
/// than [pageSize] items (or none) is the last page.
///
/// Call [dispose] when you created the controller yourself.
class InfiniteListController<T> extends ChangeNotifier {
  /// Creates a controller that loads pages with [fetchPage].
  ///
  /// Set [pageSize] to stop after a short page instead of making one extra
  /// request that returns nothing.
  InfiniteListController({
    required FetchPage<T> fetchPage,
    this.pageSize,
    this.onError,
  }) : _fetchPage = fetchPage;

  final FetchPage<T> _fetchPage;

  /// Items per page, used to detect the last page early. Optional.
  final int? pageSize;

  /// Called whenever loading a page fails.
  final PageErrorCallback? onError;

  final List<T> _items = [];
  late final UnmodifiableListView<T> _itemsView = UnmodifiableListView(_items);
  int _nextPage = 1;
  int _generation = 0;
  bool _hasMore = true;
  bool _isLoading = false;
  bool _isDisposed = false;
  Object? _error;

  /// Items loaded so far, in order. Read only.
  List<T> get items => _itemsView;

  /// Whether a page is loading right now.
  bool get isLoading => _isLoading;

  /// Whether more pages may exist.
  bool get hasMore => _hasMore;

  /// The error of the last failed load, or null.
  Object? get error => _error;

  /// Whether the last load failed and has not been retried yet.
  bool get hasError => _error != null;

  /// Whether [loadNextPage] would start a load.
  bool get canLoadMore => _hasMore && !_isLoading && !hasError;

  /// Loads the next page and appends it. Does nothing while a page is loading,
  /// after the last page, or while an error is waiting for [retry].
  Future<void> loadNextPage() async {
    if (!canLoadMore) return;
    await _load(page: _nextPage, replaceItems: false);
  }

  /// Reloads from the first page. Current items stay visible until the new
  /// first page arrives, and stay if it fails. Replaces a load in progress.
  Future<void> refresh() => _load(page: 1, replaceItems: true);

  /// Clears all items and loads from the first page, showing the loading state.
  /// Use it when the query changes, for example a new search term.
  Future<void> reset() {
    _generation++;
    _items.clear();
    _nextPage = 1;
    _hasMore = true;
    _isLoading = false;
    _error = null;
    notifyListeners();
    return loadNextPage();
  }

  /// Tries again after a failed load.
  Future<void> retry() {
    _error = null;
    notifyListeners();
    return _items.isEmpty ? _load(page: 1, replaceItems: true) : loadNextPage();
  }

  /// Inserts [item] at [index], for example after the user creates one.
  void insert(int index, T item) {
    _items.insert(index, item);
    notifyListeners();
  }

  /// Replaces the item at [index].
  void update(int index, T item) {
    _items[index] = item;
    notifyListeners();
  }

  /// Removes every item matching [test].
  void removeWhere(bool Function(T item) test) {
    _items.removeWhere(test);
    notifyListeners();
  }

  @override
  void dispose() {
    _isDisposed = true;
    super.dispose();
  }

  Future<void> _load({required int page, required bool replaceItems}) async {
    final generation = ++_generation;
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      final fetched = await _fetchPage(page);
      if (_isOutdated(generation)) return;
      if (replaceItems) _items.clear();
      _items.addAll(fetched);
      _nextPage = page + 1;
      _hasMore =
          fetched.isNotEmpty &&
          (pageSize == null || fetched.length >= pageSize!);
      _isLoading = false;
    } catch (error, stackTrace) {
      if (_isOutdated(generation)) return;
      _isLoading = false;
      final keepsShowingItems = replaceItems && _items.isNotEmpty;
      _error = keepsShowingItems ? null : error;
      onError?.call(error, stackTrace);
    }
    notifyListeners();
  }

  bool _isOutdated(int generation) => _isDisposed || generation != _generation;
}
