import 'package:dan_z_i_n_g/custom_code/widgets/dan_zing_o_g_wave.dart';
import 'package:flutter_test/flutter_test.dart';
import 'widget_preview_test_support.dart';

void main() {
  testWidgets('Preview DanZingOGWave', (tester) async {
    await pumpWidgetPreview(tester, DanZingOGWave());

    expect(find.byType(DanZingOGWave), findsOneWidget);
  });
}
