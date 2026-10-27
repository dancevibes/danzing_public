import 'package:dan_z_i_n_g/custom_code/widgets/dance_circle_wave.dart';
import 'package:flutter_test/flutter_test.dart';
import 'widget_preview_test_support.dart';

void main() {
  testWidgets('Preview DanceCircleWave', (tester) async {
    await pumpWidgetPreview(tester, DanceCircleWave());

    expect(find.byType(DanceCircleWave), findsOneWidget);
  });
}
