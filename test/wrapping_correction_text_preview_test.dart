import 'package:dan_z_i_n_g/custom_code/widgets/wrapping_correction_text.dart';
import 'package:flutter_test/flutter_test.dart';
import 'widget_preview_test_support.dart';

void main() {
  testWidgets('Preview WrappingCorrectionText', (tester) async {
    await pumpWidgetPreview(
      tester,
      WrappingCorrectionText(text: 'Preview content'),
    );

    expect(find.byType(WrappingCorrectionText), findsOneWidget);
  });
}
