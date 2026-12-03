import "package:flutter_test/flutter_test.dart";
import "package:infinite_listview_package/infinite_listview_package.dart";

void main() {
  test("loads pages in order and stops on an empty page", () async {
    final requested = <int>[];
    final controller = InfiniteListController<int>(
      fetchPage: (page) async {
        requested.add(page);
        return page <= 2 ? [page] : [];
      },
    );

    await controller.loadNextPage();
    await controller.loadNextPage();
    await controller.loadNextPage();
    await controller.loadNextPage();

    expect(controller.items, [1, 2]);
    expect(requested, [1, 2, 3]);
    expect(controller.hasMore, isFalse);
  });

  test("a short page ends the list without another request", () async {
    final requested = <int>[];
    final controller = InfiniteListController<int>(
      pageSize: 2,
      fetchPage: (page) async {
        requested.add(page);
        return [1];
      },
    );

    await controller.loadNextPage();
    await controller.loadNextPage();

    expect(requested, [1]);
    expect(controller.hasMore, isFalse);
  });

  test("retry loads the same page again after an error", () async {
    var shouldFail = true;
    final errors = <Object>[];
    final controller = InfiniteListController<int>(
      onError: (error, _) => errors.add(error),
      fetchPage: (page) async {
        if (shouldFail) throw "boom";
        return [page];
      },
    );

    await controller.loadNextPage();
    expect(controller.error, "boom");
    expect(errors, ["boom"]);

    await controller.loadNextPage();
    expect(controller.items, isEmpty);

    shouldFail = false;
    await controller.retry();
    expect(controller.items, [1]);
    expect(controller.hasError, isFalse);
  });

  test("refresh keeps items when it fails", () async {
    var shouldFail = false;
    final controller = InfiniteListController<int>(
      fetchPage: (page) async {
        if (shouldFail) throw "boom";
        return [page];
      },
    );
    await controller.loadNextPage();

    shouldFail = true;
    await controller.refresh();

    expect(controller.items, [1]);
    expect(controller.hasError, isFalse);
  });

  test("refresh replaces items and ignores the page it interrupted", () async {
    final controller = InfiniteListController<String>(
      fetchPage: (page) async {
        if (page == 2) {
          await Future<void>.delayed(const Duration(milliseconds: 20));
          return ["stale"];
        }
        return ["fresh"];
      },
    );
    await controller.loadNextPage();
    final slowNextPage = controller.loadNextPage();

    await controller.refresh();
    await slowNextPage;

    expect(controller.items, ["fresh"]);
  });

  test("reset clears items before loading again", () async {
    final controller = InfiniteListController<int>(
      fetchPage: (page) async => [page],
    );
    await controller.loadNextPage();
    await controller.loadNextPage();

    await controller.reset();

    expect(controller.items, [1]);
  });

  test("insert, update and removeWhere change the items", () async {
    final controller = InfiniteListController<int>(
      fetchPage: (page) async => [1, 2, 3],
    );
    await controller.loadNextPage();

    controller.insert(0, 0);
    controller.update(1, 10);
    controller.removeWhere((item) => item == 3);

    expect(controller.items, [0, 10, 2]);
  });
}
