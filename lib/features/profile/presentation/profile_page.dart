import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/api/api_exception.dart';
import '../../../core/auth/auth_controller.dart';
import '../../../core/auth/user_role.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../core/routing/app_router.dart';
import '../../../core/utils/error_text.dart';
import '../../../shared/widgets/state_views.dart';
import '../../../shared/widgets/tactile_button.dart';
import '../data/profile_repository.dart';

class ProfilePage extends ConsumerWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return ref.watch(profileProvider).when(
          loading: () => const LoadingView(),
          error: (e, _) => ErrorView(
            message: errorText(l10n, e),
            onRetry: () => ref.invalidate(profileProvider),
          ),
          data: (profile) =>
              _ProfileForm(key: ValueKey(profile['id']), profile: profile),
        );
  }
}

class _ProfileForm extends ConsumerStatefulWidget {
  const _ProfileForm({super.key, required this.profile});

  final Map<String, dynamic> profile;

  @override
  ConsumerState<_ProfileForm> createState() => _ProfileFormState();
}

class _ProfileFormState extends ConsumerState<_ProfileForm> {
  final _form = GlobalKey<FormState>();
  late Map<String, dynamic> _saved = widget.profile;
  final Map<String, TextEditingController> _fields = {};
  bool _busy = false;
  String? _error;

  /// Max lengths from the backend's UpdateProfileDto.
  late final Map<String, int> _limits = {
    'displayName': 200,
    'firstName': 100,
    'lastName': 100,
    'email': 200,
    'phone': 30,
    'address': 300,
    if (widget.profile['role'] == UserRole.student.wire) ...{
      'school': 150,
      'schoolYear': 100,
    },
  };

  String _original(String key) => (_saved[key] as String?) ?? '';

  TextEditingController _field(String key) => _fields.putIfAbsent(
      key, () => TextEditingController(text: _original(key)));

  @override
  void dispose() {
    for (final c in _fields.values) {
      c.dispose();
    }
    super.dispose();
  }

  String _label(AppLocalizations l, String key) => switch (key) {
        'displayName' => l.displayName,
        'firstName' => l.firstName,
        'lastName' => l.lastName,
        'email' => l.email,
        'phone' => l.phone,
        'address' => l.address,
        'school' => l.school,
        _ => l.schoolYear,
      };

  String? _validate(AppLocalizations l, String key, String? value) {
    final v = (value ?? '').trim();
    // Names may be missing on an account, but are not erased once set.
    final isName = key == 'firstName' || key == 'lastName';
    if (isName && v.isEmpty && _original(key).isNotEmpty) {
      return l.requiredField;
    }
    if (key == 'email' &&
        v.isNotEmpty &&
        !RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(v)) {
      return l.invalidEmail;
    }
    return null;
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    // Send only what changed. An emptied email is cleared with null.
    final changes = <String, dynamic>{};
    for (final key in _limits.keys) {
      final value = _field(key).text.trim();
      if (value == _original(key)) continue;
      changes[key] = key == 'email' && value.isEmpty ? null : value;
    }
    if (changes.isEmpty) return;

    setState(() {
      _busy = true;
      _error = null;
    });
    final userId = _saved['id'] as String;
    final auth = ref.read(authControllerProvider.notifier);
    try {
      final updated =
          await ref.read(profileRepositoryProvider).update(userId, changes);
      await auth.updateUser(userId,
          displayName: updated['displayName'] as String?);
      if (mounted) setState(() => _saved = updated);
      messenger.showSnackBar(SnackBar(content: Text(l10n.profileSaved)));
    } catch (e) {
      if (mounted) {
        setState(() => _error =
            e is ApiException && e.kind == ApiErrorKind.conflict
                ? l10n.errEmailTaken
                : errorText(l10n, e));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Form(
      key: _form,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(_saved['username'] as String? ?? '',
                style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 16),
            if (_error != null) MessageBanner(text: _error!, isError: true),
            for (final entry in _limits.entries) ...[
              TextFormField(
                key: Key('profile-${entry.key}'),
                controller: _field(entry.key),
                enabled: !_busy,
                maxLength: entry.value,
                keyboardType: switch (entry.key) {
                  'email' => TextInputType.emailAddress,
                  'phone' => TextInputType.phone,
                  _ => TextInputType.text,
                },
                decoration: InputDecoration(
                    labelText: _label(l10n, entry.key), counterText: ''),
                validator: (v) => _validate(l10n, entry.key, v),
              ),
              const SizedBox(height: 12),
            ],
            const SizedBox(height: 8),
            TactileButton(label: l10n.save, loading: _busy, onPressed: _save),
            const SizedBox(height: 16),
            OutlinedButton(
              onPressed: () => context.push(Routes.changePassword),
              child: Text(l10n.changePassword),
            ),
          ],
        ),
      ),
    );
  }
}
