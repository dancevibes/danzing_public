import 'package:dan_z_i_n_g/custom_code/widgets/upload_animation_widget.dart';
import 'package:flutter_test/flutter_test.dart';
import 'widget_preview_test_support.dart';

void main() {
  testWidgets('Preview UploadAnimationWidget', (tester) async {
    await pumpWidgetPreview(tester, UploadAnimationWidget());

    expect(find.byType(UploadAnimationWidget), findsOneWidget);
  });
}
