import '../api/api_exception.dart';
import '../localization/app_localizations.dart';

/// User-facing text for an API failure. Server messages are English, so known
/// kinds are mapped to localized strings instead of showing them raw.
String errorText(AppLocalizations l10n, Object error, {bool isLogin = false}) {
  if (error is ApiException) {
    switch (error.kind) {
      case ApiErrorKind.network:
        return l10n.errNetwork;
      case ApiErrorKind.timeout:
        return l10n.errTimeout;
      case ApiErrorKind.server:
        return l10n.errServer;
      case ApiErrorKind.unauthorized:
        if (isLogin) return l10n.errInvalidCredentials;
        return l10n.sessionExpired;
      default:
        return l10n.errUnknown;
    }
  }
  return l10n.errUnknown;
}
