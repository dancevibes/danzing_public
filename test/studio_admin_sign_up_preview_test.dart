import 'package:dan_z_i_n_g/acct_setup/studio_admin_sign_up/studio_admin_sign_up_widget.dart';
import 'package:flutter_test/flutter_test.dart';
import 'widget_preview_test_support.dart';

void main() {
  testWidgets('Preview StudioAdminSignUpWidget', (tester) async {
    await pumpWidgetPreview(tester, StudioAdminSignUpWidget());

    expect(find.byType(StudioAdminSignUpWidget), findsOneWidget);
  });
}
