import 'package:flutter/material.dart';
import 'package:dan_z_i_n_g/custom_code/widgets/danzing_onboarding_widget.dart';
import 'package:flutter_test/flutter_test.dart';
import 'widget_preview_test_support.dart';

void main() {
  testWidgets('Preview DanzingOnboardingWidget', (tester) async {
    await pumpWidgetPreview(
      tester,
      Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          DanzingOnboardingWidget(
            displayName: 'Jordan Preview',
            userRole: 'dancer',
            isAdmin: false,
            isIndependent: false,
            userId: 'preview-user',
            width: 360,
            height: 640,
          ),
          OnboardingResumeChevron(
            userRole: 'dancer',
            isAdmin: false,
            isIndependent: false,
            width: 44,
            height: 44,
          ),
        ],
      ),
    );

    expect(find.byType(DanzingOnboardingWidget), findsOneWidget);
    expect(find.byType(OnboardingResumeChevron), findsOneWidget);
  });
}
