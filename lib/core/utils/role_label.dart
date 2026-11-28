import '../auth/user_role.dart';
import '../localization/app_localizations.dart';

String roleLabel(AppLocalizations l, UserRole r) => switch (r) {
      UserRole.priest => l.rolePriest,
      UserRole.admin => l.roleAdmin,
      UserRole.instructor => l.roleInstructor,
      UserRole.parent => l.roleParent,
      UserRole.student => l.roleStudent,
    };
