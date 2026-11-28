import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/auth/auth_controller.dart';
import '../../../shared/data/api_data.dart';
import '../../../shared/l10n.dart';
import '../../../shared/widgets/form_page.dart';
import '../../../shared/widgets/state_views.dart';
import '../../../shared/widgets/tactile_button.dart';

/// The student's one-time details step, `PATCH /users/complete-profile`.
///
/// The web form also asks for parent names and phones, but the backend DTO has
/// no such fields and strips them, so they are not collected here.
class CompleteProfilePage extends ConsumerWidget {
  const CompleteProfilePage({super.key});

  Future<void> _fill(BuildContext context, WidgetRef ref) async {
    final l = context.l;
    final user = ref.read(authControllerProvider).session?.user;
    if (user == null) return;
    final auth = ref.read(authControllerProvider.notifier);
    var saved = false;
    await openForm(
      context,
      title: l.completeProfile,
      fields: [
        FieldSpec('dateOfBirth', l.dateOfBirth,
            type: FieldType.date, required: true),
        FieldSpec('phone', l.phone, required: true, maxLength: 30),
        FieldSpec('address', l.address, required: true, maxLength: 300),
        FieldSpec('school', l.school, required: true, maxLength: 150),
        FieldSpec('schoolYear', l.schoolYear, required: true, maxLength: 100),
      ],
      submit: (api, Json values) async {
        await api.patch<Object?>('/users/complete-profile', body: values);
        saved = true;
      },
    );
    // After the form has closed, so the router redirect does not race it.
    if (saved) await auth.updateUser(user.id, isProfileComplete: true);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) => Scaffold(
        appBar: AppBar(
          title: Text(context.l.completeProfile),
          actions: [
            IconButton(
              tooltip: context.l.signOut,
              icon: const Icon(Icons.logout),
              onPressed: () =>
                  ref.read(authControllerProvider.notifier).signOut(),
            ),
          ],
        ),
        body: SafeArea(
          child: EmptyView(
            icon: Icons.badge_outlined,
            message: context.l.completeProfileHint,
            action: TactileButton(
              label: context.l.completeProfile,
              onPressed: () => _fill(context, ref),
            ),
          ),
        ),
      );
}
