import 'package:dan_z_i_n_g/components/global_list_controls/global_list_controls.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'widget_preview_test_support.dart';

void main() {
  testWidgets('Preview GlobalListControls', (tester) async {
    await pumpWidgetPreview(
      tester,
      GlobalListControls(
        controller: TextEditingController(text: 'Preview content'),
        sort: GlobalListSort.latest,
        onQueryChanged: (_) {},
        onSortChanged: (_) {},
      ),
    );

    expect(find.byType(GlobalListControls), findsOneWidget);
  });
}
