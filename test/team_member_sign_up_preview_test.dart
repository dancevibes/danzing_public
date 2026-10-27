import 'package:dan_z_i_n_g/acct_setup/team_member_sign_up/team_member_sign_up_widget.dart';
import 'package:flutter_test/flutter_test.dart';
import 'widget_preview_test_support.dart';

void main() {
  testWidgets('Preview TeamMemberSignUpWidget', (tester) async {
    await pumpWidgetPreview(tester, TeamMemberSignUpWidget());

    expect(find.byType(TeamMemberSignUpWidget), findsOneWidget);
  });
}
