import 'package:dan_z_i_n_g/acct_setup/log_in_page/log_in_page_widget.dart';
import 'package:flutter_test/flutter_test.dart';
import 'widget_preview_test_support.dart';

void main() {
  testWidgets('Preview LogInPageWidget', (tester) async {
    await pumpWidgetPreview(tester, LogInPageWidget());

    expect(find.byType(LogInPageWidget), findsOneWidget);
  });
}
