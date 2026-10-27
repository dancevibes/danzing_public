import 'package:dan_z_i_n_g/pages/profile_info/profile_info_widget.dart';
import 'package:flutter_test/flutter_test.dart';
import 'widget_preview_test_support.dart';

void main() {
  testWidgets('Preview ProfileInfoWidget', (tester) async {
    await initializeWidgetPreviewFirebase();
    await pumpWidgetPreview(
      tester,
      ProfileInfoWidget(
        userRole: 'Preview content',
        userRef: previewFirestoreReference('users', 'preview-user'),
      ),
    );

    expect(find.byType(ProfileInfoWidget), findsOneWidget);
  });
}
