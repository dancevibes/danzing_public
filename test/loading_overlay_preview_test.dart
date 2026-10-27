import 'package:dan_z_i_n_g/components/loading_overlay/loading_overlay_widget.dart';
import 'package:flutter_test/flutter_test.dart';
import 'widget_preview_test_support.dart';

void main() {
  testWidgets('Preview LoadingOverlayWidget', (tester) async {
    await pumpWidgetPreview(tester, LoadingOverlayWidget());

    expect(find.byType(LoadingOverlayWidget), findsOneWidget);
  });
}
