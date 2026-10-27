import 'package:dan_z_i_n_g/acct_setup/independent_sign_up/independent_sign_up_widget.dart';
import 'package:flutter_test/flutter_test.dart';
import 'widget_preview_test_support.dart';

void main() {
  testWidgets('Preview IndependentSignUpWidget', (tester) async {
    await pumpWidgetPreview(tester, IndependentSignUpWidget());

    expect(find.byType(IndependentSignUpWidget), findsOneWidget);
  });
}
