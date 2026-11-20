import 'package:flutter/material.dart';

class RetainedIndexedStack extends StatefulWidget {
  const RetainedIndexedStack({
    super.key,
    required this.index,
    required this.children,
  }) : assert(index >= 0 && index < children.length);

  final int index;
  final List<Widget> children;

  @override
  State<RetainedIndexedStack> createState() => _RetainedIndexedStackState();
}

class _RetainedIndexedStackState extends State<RetainedIndexedStack> {
  late final Set<int> _visitedIndices = {widget.index};

  @override
  void didUpdateWidget(RetainedIndexedStack oldWidget) {
    super.didUpdateWidget(oldWidget);
    _visitedIndices.add(widget.index);
  }

  @override
  Widget build(BuildContext context) {
    return IndexedStack(
      index: widget.index,
      children: List<Widget>.generate(widget.children.length, (index) {
        return KeyedSubtree(
          key: ValueKey(index),
          child: _visitedIndices.contains(index)
              ? TickerMode(
                  enabled: index == widget.index,
                  child: widget.children[index],
                )
              : const SizedBox.shrink(),
        );
      }),
    );
  }
}
