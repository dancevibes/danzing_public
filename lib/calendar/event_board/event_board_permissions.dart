bool eventBoardIsAdminForRole({
  required bool isAdmin,
  required String userRole,
}) =>
    isAdmin || userRole.toLowerCase() == 'admin';

bool eventBoardIsIndependentForRole({
  required bool isIndependent,
  required String userRole,
}) =>
    isIndependent || userRole.toLowerCase() == 'independent';

bool canManageEventBoardForRole({
  required bool isAdmin,
  required bool isIndependent,
  required String userRole,
}) =>
    eventBoardIsAdminForRole(isAdmin: isAdmin, userRole: userRole) ||
    eventBoardIsIndependentForRole(
      isIndependent: isIndependent,
      userRole: userRole,
    );

bool canManageEventAnnouncementForRole({
  required bool isAdmin,
  required bool isIndependent,
  required String userRole,
}) =>
    canManageEventBoardForRole(
      isAdmin: isAdmin,
      isIndependent: isIndependent,
      userRole: userRole,
    ) ||
    userRole.toLowerCase() == 'teacher';

String eventBoardRoleLabelForRole({
  required bool isAdmin,
  required bool isIndependent,
  required String userRole,
}) {
  if (eventBoardIsAdminForRole(isAdmin: isAdmin, userRole: userRole)) {
    return 'Admin';
  }
  if (eventBoardIsIndependentForRole(
    isIndependent: isIndependent,
    userRole: userRole,
  )) {
    return 'Independent';
  }
  return userRole.isEmpty ? 'Member' : userRole;
}
