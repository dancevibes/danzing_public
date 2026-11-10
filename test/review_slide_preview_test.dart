import 'package:dan_z_i_n_g/components/review_slide/review_slide_widget.dart';
import 'package:flutter_test/flutter_test.dart';
import 'widget_preview_test_support.dart';

void main() {
  testWidgets('Preview ReviewSlideWidget', (tester) async {
    await pumpWidgetPreview(tester, ReviewSlideWidget(height: 200, width: 500));

    expect(find.byType(ReviewSlideWidget), findsOneWidget);
  });
}
