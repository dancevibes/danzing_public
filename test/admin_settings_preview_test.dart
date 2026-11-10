import 'package:dan_z_i_n_g/settings_pages/admin_settings/admin_settings_widget.dart';
import 'package:flutter_test/flutter_test.dart';
import 'widget_preview_test_support.dart';

void main() {
  testWidgets('Preview AdminSettingsWidget', (tester) async {
    setPreviewAuthenticatedUser();
    await pumpWidgetPreview(tester, AdminSettingsWidget());

    expect(find.byType(AdminSettingsWidget), findsOneWidget);
  });
}
