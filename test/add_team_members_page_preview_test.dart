import 'package:dan_z_i_n_g/auth/firebase_auth/auth_util.dart' as auth_util;
import 'package:dan_z_i_n_g/acct_setup/add_team_members_page/add_team_members_page_widget.dart';
import 'package:dan_z_i_n_g/backend/schema/users_record.dart';
import 'package:flutter_test/flutter_test.dart';
import 'widget_preview_test_support.dart';

void main() {
  testWidgets('Preview AddTeamMembersPageWidget', (tester) async {
    final teamReference = PreviewDocumentReference(
      data: {'joinCode': 'PREVIEW'},
    );
    setPreviewAuthenticatedUser();
    auth_util.currentUserDocument = UsersRecord.getDocumentFromData({
      'teamRef': teamReference,
    }, PreviewDocumentReference());

    await pumpWidgetPreview(tester, AddTeamMembersPageWidget());

    expect(find.byType(AddTeamMembersPageWidget), findsOneWidget);
  });
}
