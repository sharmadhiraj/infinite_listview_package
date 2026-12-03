## 2.0.0

Rewritten around plain widgets and a controller. Breaking changes, see the
migration below.

* Added `InfiniteListView` and `InfiniteGridView`: pass `fetchPage` and `itemBuilder`, no subclass needed
* Added `InfiniteListController` to refresh, reset, retry, insert, update and remove items from outside
* Added `pageSize` to end the list on a short page without an extra request
* Added `endBuilder`, `separatorBuilder`, `header`, `itemKey`, `scrollDirection` and `reverse`
* Added pull to refresh and retry on the empty, loading and error screens
* Fixed a refresh racing with a page that was still loading
* Fixed a separator being drawn between the last item and the footer
* Raised the minimum to Flutter 3.38

Migrating from 1.x:

* Replace `extends InfiniteListView<T>` with `InfiniteListView<T>(...)`
* `getListData(page)` becomes `fetchPage: (page) => ...`, and `page` is now a non-null `int`
* `getItemWidget(item)` becomes `itemBuilder: (context, item, index) => ...`
* `getLoadingWidget`, `getEmptyStateWidget`, `getErrorWidget` and `getPaginationLoadingWidget` become `loadingBuilder`, `emptyBuilder`, `errorBuilder` and `pageLoadingBuilder`
* Error builders now receive a `retry` callback. Tapping the widget no longer retries on its own
* `getPaginationErrorWidget` becomes `pageErrorBuilder`
* `getSeparatorWidget` becomes `separatorBuilder`
* `enablePullToRefresh()` becomes `pullToRefresh`
* `headerWidget` becomes `header`
* `onAllItemsLoaded` is replaced by `endBuilder` or `controller.hasMore`

## 1.1.0

* Fixed concurrent fetch guard to prevent duplicate pages on fast scrolls
* Added pull-to-refresh support (`enablePullToRefresh()`, defaults to enabled)
* Added empty state widget (`getEmptyStateWidget()`)
* Added separator support (`getSeparatorWidget()`)
* Added `scrollController` parameter for programmatic scrolling
* Added `padding` parameter for list content insets
* Added `physics` parameter for custom scroll physics
* Added `shrinkWrap` parameter for embedding in a `Column` or parent scroll view
* Added `nextPageThreshold` parameter (replaces hardcoded value of 5)
* Added `headerWidget` parameter for a widget that scrolls with the list
* Added `onAllItemsLoaded` callback for end-of-list notification
* Added `onError` callback for external error handling (analytics, crash reporting)

## 1.0.3

* Dynamic per page count value

## 1.0.2

* Implement Infinite ListView Widget
