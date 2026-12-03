import "package:flutter/material.dart";
import "package:flutter_test/flutter_test.dart";
import "package:infinite_listview_package/infinite_listview_package.dart";

Widget _app(Widget child) {
  return MaterialApp(home: Scaffold(body: child));
}

Widget _row(BuildContext context, int item, int index) {
  return SizedBox(height: 100, child: Text("Item $item"));
}

void main() {
  testWidgets("shows the first page and loads more while scrolling", (
    tester,
  ) async {
    final requested = <int>[];
    await tester.pumpWidget(
      _app(
        InfiniteListView<int>(
          pageSize: 10,
          fetchPage: (page) async {
            requested.add(page);
            return List.generate(10, (i) => (page - 1) * 10 + i);
          },
          itemBuilder: _row,
          pageLoadingBuilder: (context) => const SizedBox.shrink(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text("Item 0"), findsOneWidget);
    expect(requested, [1, 2]);

    for (var i = 0; i < 2; i++) {
      await tester.drag(find.byType(CustomScrollView), const Offset(0, -2000));
      await tester.pumpAndSettle();
    }
    expect(requested.length, greaterThan(2));
  });

  testWidgets("shows the empty state", (tester) async {
    await tester.pumpWidget(
      _app(
        InfiniteListView<int>(
          fetchPage: (page) async => [],
          itemBuilder: _row,
          emptyBuilder: (context) => const Text("No posts"),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text("No posts"), findsOneWidget);
  });

  testWidgets("shows the loading state before the first page", (tester) async {
    await tester.pumpWidget(
      _app(
        InfiniteListView<int>(
          pageSize: 5,
          fetchPage: (page) =>
              Future.delayed(const Duration(seconds: 1), () => [1]),
          itemBuilder: _row,
        ),
      ),
    );
    await tester.pump();
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    await tester.pump(const Duration(seconds: 2));
    expect(find.text("Item 1"), findsOneWidget);
  });

  testWidgets("retry recovers from a first page error", (tester) async {
    var shouldFail = true;
    await tester.pumpWidget(
      _app(
        InfiniteListView<int>(
          pageSize: 5,
          fetchPage: (page) async {
            if (shouldFail) throw "boom";
            return [1];
          },
          itemBuilder: _row,
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text("Something went wrong."), findsOneWidget);

    shouldFail = false;
    await tester.tap(find.text("Retry"));
    await tester.pumpAndSettle();
    expect(find.text("Item 1"), findsOneWidget);
  });

  testWidgets("shows an inline error when a later page fails", (tester) async {
    await tester.pumpWidget(
      _app(
        InfiniteListView<int>(
          fetchPage: (page) async {
            if (page == 2) throw "boom";
            return [1];
          },
          itemBuilder: _row,
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text("Item 1"), findsOneWidget);
    expect(find.text("Could not load more."), findsOneWidget);
  });

  testWidgets("shows the end banner after the last page", (tester) async {
    await tester.pumpWidget(
      _app(
        InfiniteListView<int>(
          pageSize: 5,
          fetchPage: (page) async => [1],
          itemBuilder: _row,
          endBuilder: (context) => const Text("The end"),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text("The end"), findsOneWidget);
  });

  testWidgets("pull to refresh reloads from the first page", (tester) async {
    var loads = 0;
    await tester.pumpWidget(
      _app(
        InfiniteListView<String>(
          pageSize: 5,
          fetchPage: (page) async => ["Load ${++loads}"],
          itemBuilder: (context, item, index) =>
              SizedBox(height: 100, child: Text(item)),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text("Load 1"), findsOneWidget);

    await tester.drag(find.byType(CustomScrollView), const Offset(0, 400));
    await tester.pumpAndSettle();
    expect(find.text("Load 2"), findsOneWidget);
    expect(find.text("Load 1"), findsNothing);
  });

  testWidgets("works with an external controller", (tester) async {
    final controller = InfiniteListController<int>(
      pageSize: 5,
      fetchPage: (page) async => [1, 2],
    );
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      _app(
        InfiniteListView<int>(
          controller: controller,
          itemBuilder: _row,
          separatorBuilder: (context, index) => const Divider(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(Divider), findsOneWidget);

    controller.insert(0, 0);
    await tester.pump();
    expect(find.text("Item 0"), findsOneWidget);
  });

  testWidgets("does not dispose a controller that is swapped out", (
    tester,
  ) async {
    final controller = InfiniteListController<int>(
      pageSize: 5,
      fetchPage: (page) async => [1, 2],
    );
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      _app(InfiniteListView<int>(controller: controller, itemBuilder: _row)),
    );
    await tester.pumpAndSettle();

    await tester.pumpWidget(
      _app(
        InfiniteListView<int>(
          pageSize: 5,
          fetchPage: (page) async => [3],
          itemBuilder: _row,
        ),
      ),
    );
    await tester.pumpAndSettle();
    controller.insert(0, 0);
    expect(controller.items.first, 0);
  });

  testWidgets("keeps item state when items move with itemKey", (tester) async {
    final controller = InfiniteListController<int>(
      pageSize: 5,
      fetchPage: (page) async => [1, 2, 3],
    );
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      _app(
        InfiniteListView<int>(
          controller: controller,
          itemKey: (item) => item,
          itemBuilder: (context, item, index) => _Counter(item),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text("Counter 2: 0"));
    await tester.pump();
    expect(find.text("Counter 2: 1"), findsOneWidget);

    controller.insert(0, 0);
    await tester.pump();
    expect(find.text("Counter 2: 1"), findsOneWidget);
  });

  testWidgets("grid shows items and full width states", (tester) async {
    await tester.pumpWidget(
      _app(
        InfiniteGridView<int>(
          pageSize: 4,
          fetchPage: (page) async => [1, 2, 3],
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            mainAxisExtent: 100,
          ),
          itemBuilder: (context, item, index) => Text("Tile $item"),
          endBuilder: (context) => const Text("The end"),
          padding: const EdgeInsets.all(16),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text("Tile 3"), findsOneWidget);
    expect(find.text("The end"), findsOneWidget);
  });

  testWidgets("states stay laid out with padding and a header", (tester) async {
    await tester.pumpWidget(
      _app(
        InfiniteListView<int>(
          fetchPage: (page) async => [],
          itemBuilder: _row,
          padding: const EdgeInsets.all(16),
          header: const Text("Header"),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text("Header"), findsOneWidget);
    expect(find.text("Nothing to show yet."), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}

class _Counter extends StatefulWidget {
  const _Counter(this.id);

  final int id;

  @override
  State<_Counter> createState() => _CounterState();
}

class _CounterState extends State<_Counter> {
  int _count = 0;

  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: () => setState(() => _count++),
      child: Text("Counter ${widget.id}: $_count"),
    );
  }
}
