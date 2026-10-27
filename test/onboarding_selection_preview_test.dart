import 'package:dan_z_i_n_g/acct_setup/onboarding_selection/onboarding_selection_widget.dart';
import 'package:flutter_test/flutter_test.dart';
import 'widget_preview_test_support.dart';

void main() {
  testWidgets('Preview OnboardingSelectionWidget', (tester) async {
    await pumpWidgetPreview(tester, OnboardingSelectionWidget());

    expect(find.byType(OnboardingSelectionWidget), findsOneWidget);
  });
}
