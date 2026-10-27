import 'package:dan_z_i_n_g/routines/create_type_selector/create_type_selector_widget.dart';
import 'package:flutter_test/flutter_test.dart';
import 'widget_preview_test_support.dart';

void main() {
  testWidgets('Preview CreateTypeSelectorWidget', (tester) async {
    await pumpWidgetPreview(tester, CreateTypeSelectorWidget());

    expect(find.byType(CreateTypeSelectorWidget), findsOneWidget);
  });
}
