import 'package:dan_z_i_n_g/custom_code/widgets/dance_vibes_wave.dart';
import 'package:flutter_test/flutter_test.dart';
import 'widget_preview_test_support.dart';

void main() {
  testWidgets('Preview DanceVibesWave', (tester) async {
    await pumpWidgetPreview(tester, DanceVibesWave());

    expect(find.byType(DanceVibesWave), findsOneWidget);
  });
}
