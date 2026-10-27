import 'package:dan_z_i_n_g/acct_setup/parent_selection/parent_selection_widget.dart';
import 'package:flutter_test/flutter_test.dart';
import 'widget_preview_test_support.dart';

void main() {
  testWidgets('Preview ParentSelectionWidget', (tester) async {
    await initializeWidgetPreviewFirebase();
    await pumpWidgetPreview(
      tester,
      ParentSelectionWidget(
        teamRef: previewFirestoreReference('previewTeams', 'sample-team'),
      ),
    );

    expect(find.byType(ParentSelectionWidget), findsOneWidget);
  });
}
