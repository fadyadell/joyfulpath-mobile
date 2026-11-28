import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/auth/auth_controller.dart';
import '../../../core/auth/user_role.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../core/utils/error_text.dart';
import '../../../core/utils/role_label.dart';
import '../../../shared/widgets/state_views.dart';
import '../../../shared/widgets/tactile_button.dart';

class LoginPage extends ConsumerStatefulWidget {
  const LoginPage({super.key});

  @override
  ConsumerState<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends ConsumerState<LoginPage> {
  final _form = GlobalKey<FormState>();
  final _username = TextEditingController();
  final _password = TextEditingController();
  UserRole? _role;
  bool _busy = false;
  bool _obscure = true;
  String? _error;

  @override
  void dispose() {
    _username.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    final l10n = AppLocalizations.of(context);
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref.read(authControllerProvider.notifier).signIn(
            username: _username.text,
            password: _password.text,
            role: _role,
          );
      // The router redirects on success.
    } catch (e) {
      if (mounted) {
        setState(() => _error = errorText(l10n, e, isLogin: true));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final expired = ref.watch(authControllerProvider).sessionExpired;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Form(
                key: _form,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(l10n.appName,
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.headlineMedium),
                    const SizedBox(height: 8),
                    Text(l10n.loginTitle,
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.titleMedium),
                    const SizedBox(height: 24),
                    if (expired && _error == null)
                      MessageBanner(text: l10n.sessionExpired),
                    if (_error != null) MessageBanner(text: _error!, isError: true),
                    TextFormField(
                      controller: _username,
                      enabled: !_busy,
                      textInputAction: TextInputAction.next,
                      autofillHints: const [AutofillHints.username],
                      decoration: InputDecoration(labelText: l10n.username),
                      validator: (v) => (v == null || v.trim().isEmpty)
                          ? l10n.requiredField
                          : null,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _password,
                      enabled: !_busy,
                      obscureText: _obscure,
                      autofillHints: const [AutofillHints.password],
                      onFieldSubmitted: (_) => _submit(),
                      decoration: InputDecoration(
                        labelText: l10n.password,
                        suffixIcon: IconButton(
                          icon: Icon(_obscure
                              ? Icons.visibility
                              : Icons.visibility_off),
                          onPressed: () =>
                              setState(() => _obscure = !_obscure),
                        ),
                      ),
                      validator: (v) =>
                          (v == null || v.isEmpty) ? l10n.requiredField : null,
                    ),
                    const SizedBox(height: 16),
                    DropdownButtonFormField<UserRole?>(
                      initialValue: _role,
                      decoration: InputDecoration(labelText: l10n.roleOptional),
                      items: [
                        DropdownMenuItem(
                            value: null, child: Text(l10n.roleAny)),
                        for (final r in UserRole.values)
                          DropdownMenuItem(
                              value: r, child: Text(roleLabel(l10n, r))),
                      ],
                      onChanged:
                          _busy ? null : (v) => setState(() => _role = v),
                    ),
                    const SizedBox(height: 24),
                    TactileButton(
                        label: l10n.signIn, loading: _busy, onPressed: _submit),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
