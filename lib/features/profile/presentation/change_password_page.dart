import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/api/api_exception.dart';
import '../../../core/auth/auth_controller.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../core/routing/app_router.dart';
import '../../../core/utils/error_text.dart';
import '../../../shared/widgets/state_views.dart';
import '../../../shared/widgets/tactile_button.dart';
import '../data/profile_repository.dart';

/// Opened from the profile, or forced by the router while the account still
/// has a temporary password.
class ChangePasswordPage extends ConsumerStatefulWidget {
  const ChangePasswordPage({super.key});

  @override
  ConsumerState<ChangePasswordPage> createState() =>
      _ChangePasswordPageState();
}

class _ChangePasswordPageState extends ConsumerState<ChangePasswordPage> {
  /// Backend MIN_PASSWORD_LENGTH.
  static const _minLength = 8;

  final _form = GlobalKey<FormState>();
  final _current = TextEditingController();
  final _next = TextEditingController();
  final _confirm = TextEditingController();
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _current.dispose();
    _next.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    final user = ref.read(authControllerProvider).session?.user;
    if (user == null) return;
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final router = GoRouter.of(context);
    final auth = ref.read(authControllerProvider.notifier);
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref
          .read(profileRepositoryProvider)
          .changePassword(_current.text, _next.text);
      await auth.updateUser(user.id, forcePasswordChange: false);
      messenger.showSnackBar(SnackBar(content: Text(l10n.passwordChanged)));
      if (!user.forcePasswordChange && router.canPop()) {
        router.pop();
      } else {
        router.go(Routes.home);
      }
    } catch (e) {
      if (mounted) {
        // The form rules out the backend's other 400s.
        setState(() => _error =
            e is ApiException && e.kind == ApiErrorKind.validation
                ? l10n.errCurrentPassword
                : errorText(l10n, e));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Widget _passwordField(String key, TextEditingController controller,
          String label, String? Function(String) validate) =>
      Padding(
        padding: const EdgeInsets.only(bottom: 16),
        child: TextFormField(
          key: Key(key),
          controller: controller,
          enabled: !_busy,
          obscureText: true,
          maxLength: 200,
          decoration: InputDecoration(labelText: label, counterText: ''),
          validator: (v) => (v == null || v.isEmpty)
              ? AppLocalizations.of(context).requiredField
              : validate(v),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final forced = ref.watch(authControllerProvider
        .select((s) => s.session?.user.forcePasswordChange ?? false));
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.changePassword),
        actions: [
          if (forced)
            IconButton(
              tooltip: l10n.signOut,
              icon: const Icon(Icons.logout),
              onPressed: () =>
                  ref.read(authControllerProvider.notifier).signOut(),
            ),
        ],
      ),
      body: SafeArea(
        child: Form(
          key: _form,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (forced) MessageBanner(text: l10n.mustChangePassword),
                if (_error != null)
                  MessageBanner(text: _error!, isError: true),
                _passwordField('current-password', _current,
                    l10n.currentPassword, (_) => null),
                _passwordField('new-password', _next, l10n.newPassword, (v) {
                  if (v.length < _minLength) {
                    return l10n.passwordTooShort(_minLength);
                  }
                  return v == _current.text ? l10n.passwordSame : null;
                }),
                _passwordField(
                    'confirm-password',
                    _confirm,
                    l10n.confirmPassword,
                    (v) => v == _next.text ? null : l10n.passwordMismatch),
                const SizedBox(height: 8),
                TactileButton(
                    label: l10n.save, loading: _busy, onPressed: _submit),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
