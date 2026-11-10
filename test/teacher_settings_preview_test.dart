import 'package:dan_z_i_n_g/settings_pages/teacher_settings/teacher_settings_widget.dart';
import 'package:flutter_test/flutter_test.dart';
import 'widget_preview_test_support.dart';

void main() {
  testWidgets('Preview TeacherSettingsWidget', (tester) async {
    setPreviewAuthenticatedUser();
    await pumpWidgetPreview(tester, TeacherSettingsWidget());

    expect(find.byType(TeacherSettingsWidget), findsOneWidget);
  });
}
