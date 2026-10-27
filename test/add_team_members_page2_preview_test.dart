import 'package:dan_z_i_n_g/acct_setup/add_team_members_page2/add_team_members_page2_widget.dart';
import 'package:dan_z_i_n_g/auth/firebase_auth/auth_util.dart' as auth_util;
import 'package:dan_z_i_n_g/backend/schema/users_record.dart';
import 'package:flutter_test/flutter_test.dart';
import 'widget_preview_test_support.dart';

void main() {
  testWidgets('Preview AddTeamMembersPage2Widget', (tester) async {
    auth_util.currentUserDocument = UsersRecord.getDocumentFromData(
      {'teamRef': PreviewDocumentReference(data: {'joinCode': 'PREVIEW'})},
      PreviewDocumentReference(id: 'preview-user'),
    );
    await pumpWidgetPreview(tester, AddTeamMembersPage2Widget());

    expect(find.byType(AddTeamMembersPage2Widget), findsOneWidget);
  });
}
