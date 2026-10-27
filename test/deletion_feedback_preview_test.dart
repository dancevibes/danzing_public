import 'package:dan_z_i_n_g/components/deletion_feedback/deletion_feedback_widget.dart';
import 'package:flutter_test/flutter_test.dart';
import 'widget_preview_test_support.dart';

void main() {
  testWidgets('Preview DeletionFeedbackWidget', (tester) async {
    await pumpWidgetPreview(tester, DeletionFeedbackWidget());

    expect(find.byType(DeletionFeedbackWidget), findsOneWidget);
  });
}
