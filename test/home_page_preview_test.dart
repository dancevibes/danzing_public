import 'package:dan_z_i_n_g/auth/firebase_auth/auth_util.dart' as auth_util;
import 'package:dan_z_i_n_g/backend/schema/users_record.dart';
import 'package:dan_z_i_n_g/pages/home_page/home_page_widget.dart';
import 'package:flutter_test/flutter_test.dart';
import 'widget_preview_test_support.dart';

void main() {
  testWidgets('Preview HomePageWidget', (tester) async {
    await initializeWidgetPreviewFirebase();
    setPreviewAuthenticatedUser();
    auth_util.currentUserDocument = UsersRecord.getDocumentFromData({
      'display_name': 'Preview User',
    }, previewFirestoreReference('users', 'preview-user'));

    await pumpWidgetPreview(tester, HomePageWidget());

    expect(find.byType(HomePageWidget), findsOneWidget);
  });
}
