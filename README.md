# infinite_listview_package

Infinite scroll for Flutter. Give it a function that loads one page. It handles paging, loading,
empty and error states, retry and pull to refresh.

<img src="screenshots/demo.gif" alt="Demo" width="260"/>

## Install

```sh
flutter pub add infinite_listview_package
```

## Use

```
InfiniteListView<Post>(
  fetchPage: (page) => api.fetchPosts(page: page),
  itemBuilder: (context, post, index) => ListTile(title: Text(post.title)),
)
```

`page` starts at 1. Return an empty list when there is nothing more, or throw to show the error
state. Pass `pageSize` to stop after a short page without one extra request.

Use `InfiniteGridView` the same way, with a `gridDelegate`.

## Customize

Every state has a builder. Skip the ones you do not need.

```
InfiniteListView<Post>(
  fetchPage: api.fetchPosts,
  pageSize: 20,
  itemKey: (post) => post.id,
  itemBuilder: (context, post, index) => PostTile(post),
  separatorBuilder: (context, index) => const Divider(height: 1),
  loadingBuilder: (context) => const PostsSkeleton(),
  emptyBuilder: (context) => const Text("No posts yet"),
  errorBuilder: (context, error, retry) => ErrorView(onRetry: retry),
  endBuilder: (context) => const Text("You reached the end"),
  onError: (error, stackTrace) => log.error(error, stackTrace),
)
```

| Parameter                                                                            | What it does                                      |
|--------------------------------------------------------------------------------------|---------------------------------------------------|
| `loadingBuilder`                                                                     | First page is loading                             |
| `emptyBuilder`                                                                       | First page returned nothing                       |
| `errorBuilder(context, error, retry)`                                                | First page failed                                 |
| `pageLoadingBuilder`                                                                 | Next page is loading                              |
| `pageErrorBuilder(context, error, retry)`                                            | Next page failed, shown below the items           |
| `endBuilder`                                                                         | All pages loaded                                  |
| `header`                                                                             | Scrolls with the list, above the items            |
| `itemKey`                                                                            | Keeps item state when items move or are removed   |
| `nextPageThreshold`                                                                  | Items before the end that start the next load (5) |
| `pullToRefresh`                                                                      | Pull down to reload (on)                          |
| `scrollController`, `padding`, `physics`, `scrollDirection`, `reverse`, `shrinkWrap` | Same as `ListView`                                |

## Control it from outside

Create an `InfiniteListController` to refresh, reset, or edit the list. Keep it in a `State` and
dispose it.

```
final controller = InfiniteListController<Post>(fetchPage: api.fetchPosts, pageSize: 20);

InfiniteListView<Post>(controller: controller, itemBuilder: ...);

controller.refresh();                        // reload, keep items until the new page arrives
controller.reset();                          // clear and reload, for a new search term
controller.insert(0, newPost);               // add an item
controller.removeWhere((p) => p.id == id);   // remove items
```

Cursor based API? The controller holds the loaded items, so the next page can depend on the last:

```
late final controller = InfiniteListController<Post>(
  fetchPage: (_) => api.fetchPosts(after: controller.items.lastOrNull?.id),
);
```

## Performance

- Items are built lazily, only the visible ones plus a small buffer.
- One-page loads at a time, and a refresh discards a page that was still loading.
- Only the list rebuilds when state changes, not the screen around it.
- Set `itemKey` if items can be inserted, removed or reordered.
- Avoid `shrinkWrap` on long lists. It builds every item. Put the list in an `Expanded` instead.
- Keep `itemBuilder` cheap and use `const` widgets where you can.

## Migrating from 1.x

1.x used subclassing (`getItemWidget`, `getListData`). See the
[changelog](CHANGELOG.md) for the one to one mapping.

## License

MIT
