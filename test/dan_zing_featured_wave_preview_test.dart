import 'package:dan_z_i_n_g/custom_code/widgets/dan_zing_featured_wave.dart';
import 'package:flutter_test/flutter_test.dart';
import 'widget_preview_test_support.dart';

void main() {
  testWidgets('Preview DanZingFeaturedWave', (tester) async {
    await pumpWidgetPreview(tester, DanZingFeaturedWave());

    expect(find.byType(DanZingFeaturedWave), findsOneWidget);
  });
}
