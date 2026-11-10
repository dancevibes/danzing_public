import 'package:dan_z_i_n_g/settings_pages/dancer_settings/dancer_settings_widget.dart';
import 'package:flutter_test/flutter_test.dart';
import 'widget_preview_test_support.dart';

void main() {
  testWidgets('Preview DancerSettingsWidget', (tester) async {
    setPreviewAuthenticatedUser();
    await pumpWidgetPreview(tester, DancerSettingsWidget());

    expect(find.byType(DancerSettingsWidget), findsOneWidget);
  });
}
