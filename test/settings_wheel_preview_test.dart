import 'package:dan_z_i_n_g/pages/settings_wheel/settings_wheel_widget.dart';
import 'package:flutter_test/flutter_test.dart';
import 'widget_preview_test_support.dart';

void main() {
  testWidgets('Preview SettingsWheelWidget', (tester) async {
    await pumpWidgetPreview(tester, SettingsWheelWidget());

    expect(find.byType(SettingsWheelWidget), findsOneWidget);
  });
}
