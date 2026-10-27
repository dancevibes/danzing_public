import 'package:dan_z_i_n_g/components/review/review_widget.dart';
import 'package:flutter_test/flutter_test.dart';
import 'widget_preview_test_support.dart';

void main() {
  testWidgets('Preview ReviewWidget', (tester) async {
    await pumpWidgetPreview(tester, ReviewWidget());

    expect(find.byType(ReviewWidget), findsOneWidget);
  });
}
