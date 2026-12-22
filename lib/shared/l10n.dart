import 'package:material_ui/material_ui.dart';

import '../core/localization/app_localizations.dart';

extension L10nContext on BuildContext {
  AppLocalizations get l => AppLocalizations.of(this);

  bool get isArabic => Localizations.localeOf(this).languageCode == 'ar';

  /// Translated label for a status or type value the backend sends.
  String code(Object? value) => switch ('$value') {
        'present' => l.stPresent,
        'absent' => l.stAbsent,
        'late' => l.stLate,
        'excused' => l.stExcused,
        'pending' => l.stPending,
        'approved' || 'accepted' => l.stApproved,
        'rejected' => l.stRejected,
        'fulfilled' => l.stFulfilled,
        'completed' => l.stCompleted,
        'in_progress' => l.stInProgress,
        'published' => l.stPublished,
        'draft' => l.stDraft,
        final other => other,
      };
}
