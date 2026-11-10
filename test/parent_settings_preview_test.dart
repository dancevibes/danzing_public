import 'package:dan_z_i_n_g/settings_pages/parent_settings/parent_settings_widget.dart';
import 'package:flutter_test/flutter_test.dart';
import 'widget_preview_test_support.dart';

void main() {
  testWidgets('Preview ParentSettingsWidget', (tester) async {
    setPreviewAuthenticatedUser();
    await pumpWidgetPreview(tester, ParentSettingsWidget());

    expect(find.byType(ParentSettingsWidget), findsOneWidget);
  });
}
