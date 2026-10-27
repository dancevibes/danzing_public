import 'package:dan_z_i_n_g/pages/share_idea/share_idea_widget.dart';
import 'package:flutter_test/flutter_test.dart';
import 'widget_preview_test_support.dart';

void main() {
  testWidgets('Preview ShareIdeaWidget', (tester) async {
    await pumpWidgetPreview(tester, ShareIdeaWidget());

    expect(find.byType(ShareIdeaWidget), findsOneWidget);
  });
}
