import 'package:dan_z_i_n_g/settings_pages/get_d_z_fbadge/get_d_z_fbadge_widget.dart';
import 'package:flutter_test/flutter_test.dart';
import 'widget_preview_test_support.dart';

void main() {
  testWidgets('Preview GetDZFbadgeWidget', (tester) async {
    await pumpWidgetPreview(tester, GetDZFbadgeWidget());

    expect(find.byType(GetDZFbadgeWidget), findsOneWidget);
  });
}
