import 'package:dan_z_i_n_g/corrections_feature/edit_correction_item/edit_correction_item_widget.dart';
import 'package:flutter_test/flutter_test.dart';
import 'widget_preview_test_support.dart';

void main() {
  testWidgets('Preview EditCorrectionItemWidget', (tester) async {
    await pumpWidgetPreview(
      tester,
      EditCorrectionItemWidget(
        correctionText: 'Preview content',
        correctionItems: PreviewDocumentReference(),
        noteType: 'Preview content',
      ),
    );

    expect(find.byType(EditCorrectionItemWidget), findsOneWidget);
  });
}
