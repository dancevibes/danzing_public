import 'package:dan_z_i_n_g/acct_setup/user_role/user_role_widget.dart';
import 'package:flutter_test/flutter_test.dart';
import 'widget_preview_test_support.dart';

void main() {
  testWidgets('Preview UserRoleWidget', (tester) async {
    await pumpWidgetPreview(
      tester,
      UserRoleWidget(
        userRole: 'Preview content',
        userRef: PreviewDocumentReference(),
      ),
    );

    expect(find.byType(UserRoleWidget), findsOneWidget);
  });
}
