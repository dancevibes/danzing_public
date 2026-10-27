import 'package:dan_z_i_n_g/acct_setup/onboarding_choice/onboarding_choice_widget.dart';
import 'package:flutter_test/flutter_test.dart';
import 'widget_preview_test_support.dart';

void main() {
  testWidgets('Preview OnboardingChoiceWidget', (tester) async {
    await pumpWidgetPreview(tester, OnboardingChoiceWidget());

    expect(find.byType(OnboardingChoiceWidget), findsOneWidget);
  });
}
