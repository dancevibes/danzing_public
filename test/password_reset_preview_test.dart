import 'package:dan_z_i_n_g/pages/password_reset/password_reset_widget.dart';
import 'package:flutter_test/flutter_test.dart';
import 'widget_preview_test_support.dart';

void main() {
  testWidgets('Preview PasswordResetWidget', (tester) async {
    await pumpWidgetPreview(tester, PasswordResetWidget());

    expect(find.byType(PasswordResetWidget), findsOneWidget);
  });
}
