import "package:flutter/material.dart";
import "package:flutter_test/flutter_test.dart";
import "package:infinite_listview_package/infinite_listview_package.dart";

void main() {
  testWidgets("builds only visible items of a very long list", (tester) async {
    final builtItems = <int>{};
    final controller = InfiniteListController<int>(
      pageSize: 20000,
      fetchPage: (page) async => List.generate(10000, (i) => i),
    );
    addTearDown(controller.dispose);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: InfiniteListView<int>(
            controller: controller,
            itemBuilder: (context, item, index) {
              builtItems.add(item);
              return SizedBox(height: 50, child: Text("Item $item"));
            },
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(controller.items.length, 10000);
    expect(builtItems.length, lessThan(40));
  });

  testWidgets("appending a page keeps built items bounded", (tester) async {
    var builds = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: InfiniteListView<int>(
            pageSize: 100,
            pageLoadingBuilder: (context) => const SizedBox.shrink(),
            fetchPage: (page) async =>
                List.generate(100, (i) => (page - 1) * 100 + i),
            itemBuilder: (context, item, index) {
              builds++;
              return SizedBox(height: 50, child: Text("Item $item"));
            },
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final buildsAfterFirstPages = builds;

    final stopwatch = Stopwatch()..start();
    for (var i = 0; i < 40; i++) {
      await tester.drag(find.byType(CustomScrollView), const Offset(0, -600));
      await tester.pump();
    }
    stopwatch.stop();
    await tester.pumpAndSettle();

    final pages = tester.widgetList<Text>(find.textContaining("Item")).length;
    expect(pages, lessThan(40));
    expect(builds - buildsAfterFirstPages, lessThan(1500));
    expect(stopwatch.elapsedMilliseconds, lessThan(5000));
  });
}
