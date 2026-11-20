import 'package:dan_z_i_n_g/flutter_flow/retained_indexed_stack.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('keeps a tab scroll position when switching tabs', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: _TabHarness()));

    await tester.drag(
      find.byKey(const ValueKey('tab-list-0')),
      const Offset(0, -900),
    );
    await tester.pumpAndSettle();
    final itemTopBeforeSwitch = tester
        .getTopLeft(find.byKey(const ValueKey('tab-0-item-20')))
        .dy;

    await tester.tap(find.byKey(const ValueKey('show-tab-1')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('show-tab-0')));
    await tester.pumpAndSettle();

    final itemTopAfterSwitch = tester
        .getTopLeft(find.byKey(const ValueKey('tab-0-item-20')))
        .dy;
    expect(itemTopAfterSwitch, closeTo(itemTopBeforeSwitch, 0.1));
  });

  testWidgets('keeps scroll position after opening and closing a detail', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: _TabHarness()));

    final list = find.byKey(const ValueKey('tab-list-0'));
    final item = find.byKey(const ValueKey('tab-0-item-20'));
    await tester.scrollUntilVisible(
      item,
      300,
      scrollable: find.descendant(of: list, matching: find.byType(Scrollable)),
    );
    await tester.pumpAndSettle();
    final itemTopBeforeNavigation = tester.getTopLeft(item).dy;

    await tester.tap(item);
    await tester.pumpAndSettle();
    expect(find.text('Routine detail'), findsOneWidget);

    tester.state<NavigatorState>(find.byType(Navigator).first).pop();
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(item).dy, closeTo(itemTopBeforeNavigation, 0.1));
  });

  testWidgets('keeps bottom content reachable after rebuild and expansion', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: _ExpandableListHarness()));

    final list = find.byKey(const ValueKey('expandable-list'));
    final lastItem = find.byKey(const ValueKey('expandable-item-29'));
    await tester.scrollUntilVisible(
      lastItem,
      400,
      scrollable: find.descendant(of: list, matching: find.byType(Scrollable)),
    );
    await tester.pumpAndSettle();
    final itemTopBeforeRebuild = tester.getTopLeft(lastItem).dy;

    await tester.tap(find.byKey(const ValueKey('rebuild-list')));
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(lastItem).dy, closeTo(itemTopBeforeRebuild, 0.1));

    await tester.tap(find.byKey(const ValueKey('expand-last-item')));
    await tester.pumpAndSettle();
    final expandedContent = find.byKey(const ValueKey('expanded-last-content'));
    await tester.scrollUntilVisible(
      expandedContent,
      300,
      scrollable: find.descendant(of: list, matching: find.byType(Scrollable)),
    );
    await tester.pumpAndSettle();

    expect(expandedContent, findsOneWidget);
    expect(tester.getBottomLeft(expandedContent).dy, lessThanOrEqualTo(600));
  });
}

class _TabHarness extends StatefulWidget {
  const _TabHarness();

  @override
  State<_TabHarness> createState() => _TabHarnessState();
}

class _TabHarnessState extends State<_TabHarness> {
  int _index = 0;
  final _tabs = const [
    _ScrollableTab(tabIndex: 0),
    _ScrollableTab(tabIndex: 1),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: RetainedIndexedStack(index: _index, children: _tabs),
      bottomNavigationBar: Row(
        children: [
          TextButton(
            key: const ValueKey('show-tab-0'),
            onPressed: () => setState(() => _index = 0),
            child: const Text('Tab 0'),
          ),
          TextButton(
            key: const ValueKey('show-tab-1'),
            onPressed: () => setState(() => _index = 1),
            child: const Text('Tab 1'),
          ),
        ],
      ),
    );
  }
}

class _ScrollableTab extends StatelessWidget {
  const _ScrollableTab({required this.tabIndex});

  final int tabIndex;

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      key: ValueKey('tab-list-$tabIndex'),
      itemExtent: 48,
      itemCount: 30,
      itemBuilder: (context, index) => InkWell(
        key: ValueKey('tab-$tabIndex-item-$index'),
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (context) =>
                const Scaffold(body: Center(child: Text('Routine detail'))),
          ),
        ),
        child: Text('Tab $tabIndex item $index'),
      ),
    );
  }
}

class _ExpandableListHarness extends StatefulWidget {
  const _ExpandableListHarness();

  @override
  State<_ExpandableListHarness> createState() => _ExpandableListHarnessState();
}

class _ExpandableListHarnessState extends State<_ExpandableListHarness> {
  bool _expanded = false;
  int _rebuildCount = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Rebuild $_rebuildCount'),
        actions: [
          TextButton(
            key: const ValueKey('rebuild-list'),
            onPressed: () => setState(() => _rebuildCount++),
            child: const Text('Rebuild'),
          ),
        ],
      ),
      body: ListView.builder(
        key: const ValueKey('expandable-list'),
        itemCount: 30,
        itemBuilder: (context, index) {
          if (index != 29) {
            return SizedBox(
              key: ValueKey('expandable-item-$index'),
              height: 60,
              child: Text('Item $index'),
            );
          }

          return SizedBox(
            key: const ValueKey('expandable-item-29'),
            height: _expanded ? 300 : 60,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextButton(
                  key: const ValueKey('expand-last-item'),
                  onPressed: () => setState(() => _expanded = true),
                  child: const Text('Expand last item'),
                ),
                if (_expanded)
                  const SizedBox(
                    key: ValueKey('expanded-last-content'),
                    height: 240,
                    child: Text('Expanded last content'),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}
