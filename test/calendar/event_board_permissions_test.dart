import 'package:dan_z_i_n_g/calendar/event_board/event_board_permissions.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('admins and independents can manage boards and announce', () {
    expect(
      canManageEventBoardForRole(
        isAdmin: true,
        isIndependent: false,
        userRole: 'admin',
      ),
      isTrue,
    );
    expect(
      canManageEventAnnouncementForRole(
        isAdmin: false,
        isIndependent: true,
        userRole: 'dancer',
      ),
      isTrue,
    );
  });

  test('teachers can announce but cannot manage or pin', () {
    expect(
      canManageEventAnnouncementForRole(
        isAdmin: false,
        isIndependent: false,
        userRole: 'teacher',
      ),
      isTrue,
    );
    expect(
      canManageEventBoardForRole(
        isAdmin: false,
        isIndependent: false,
        userRole: 'teacher',
      ),
      isFalse,
    );
  });

  test('dancers and parents cannot create announcements or manage boards', () {
    for (final role in ['dancer', 'parent']) {
      expect(
        canManageEventAnnouncementForRole(
          isAdmin: false,
          isIndependent: false,
          userRole: role,
        ),
        isFalse,
      );
      expect(
        canManageEventBoardForRole(
          isAdmin: false,
          isIndependent: false,
          userRole: role,
        ),
        isFalse,
      );
    }
  });

  test('author role labels preserve ordinary user roles', () {
    expect(
      eventBoardRoleLabelForRole(
        isAdmin: false,
        isIndependent: false,
        userRole: 'teacher',
      ),
      'teacher',
    );
    expect(
      eventBoardRoleLabelForRole(
        isAdmin: false,
        isIndependent: false,
        userRole: '',
      ),
      'Member',
    );
  });
}
