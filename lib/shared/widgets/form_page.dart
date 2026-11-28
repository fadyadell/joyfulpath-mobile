import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/api/api_client.dart';
import '../../core/auth/auth_controller.dart';
import '../data/api_data.dart';
import '../l10n.dart';
import 'actions.dart';
import 'state_views.dart';
import 'tactile_button.dart';

enum FieldType { text, multiline, number, date, choice, toggle }

class FieldSpec {
  const FieldSpec(
    this.key,
    this.label, {
    this.type = FieldType.text,
    this.required = false,
    this.initial,
    this.options = const {},
    this.maxLength,
    this.minLength,
  });

  final String key;
  final String label;
  final FieldType type;
  final bool required;
  final Object? initial;

  /// value -> label, for [FieldType.choice].
  final Map<String, String> options;
  final int? maxLength;
  final int? minLength;
}

/// Pushes a form and sends its values. Empty optional fields are left out and
/// numbers are sent as integers. Returns true once [submit] succeeds.
Future<bool> openForm(
  BuildContext context, {
  required String title,
  required List<FieldSpec> fields,
  required Future<void> Function(ApiClient api, Json values) submit,
}) async =>
    await Navigator.of(context).push<bool>(MaterialPageRoute(
      builder: (_) =>
          _FormPage(title: title, fields: fields, submit: submit),
    )) ??
    false;

class _FormPage extends ConsumerStatefulWidget {
  const _FormPage(
      {required this.title, required this.fields, required this.submit});

  final String title;
  final List<FieldSpec> fields;
  final Future<void> Function(ApiClient api, Json values) submit;

  @override
  ConsumerState<_FormPage> createState() => _FormPageState();
}

class _FormPageState extends ConsumerState<_FormPage> {
  final _form = GlobalKey<FormState>();
  late final Map<String, TextEditingController> _text = {
    for (final f in widget.fields)
      if (f.type != FieldType.choice && f.type != FieldType.toggle)
        f.key: TextEditingController(text: '${f.initial ?? ''}'),
  };
  late final Map<String, Object?> _picked = {
    for (final f in widget.fields)
      if (f.type == FieldType.choice)
        f.key: f.options.containsKey(f.initial) ? f.initial : null
      else if (f.type == FieldType.toggle)
        f.key: f.initial == true,
  };
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    for (final c in _text.values) {
      c.dispose();
    }
    super.dispose();
  }

  Json _values() {
    final out = <String, dynamic>{};
    for (final f in widget.fields) {
      if (f.type == FieldType.choice || f.type == FieldType.toggle) {
        if (_picked[f.key] != null) out[f.key] = _picked[f.key];
        continue;
      }
      final v = _text[f.key]!.text.trim();
      if (v.isEmpty) continue;
      out[f.key] = f.type == FieldType.number ? int.parse(v) : v;
    }
    return out;
  }

  String? _validate(FieldSpec f, String? value) {
    final v = (value ?? '').trim();
    if (v.isEmpty) return f.required ? context.l.requiredField : null;
    if (f.type == FieldType.number && (int.tryParse(v) ?? -1) < 0) {
      return context.l.invalidNumber;
    }
    if (f.minLength != null && v.length < f.minLength!) {
      return context.l.passwordTooShort(f.minLength!);
    }
    return null;
  }

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    final l = context.l;
    final navigator = Navigator.of(context);
    final container = ProviderScope.containerOf(context, listen: false);
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await widget.submit(ref.read(apiClientProvider), _values());
      container.invalidate(apiGetProvider);
      if (mounted) navigator.pop(true);
    } catch (e) {
      if (mounted) {
        setState(() {
          _busy = false;
          _error = actionErrorText(l, e);
        });
      }
    }
  }

  Future<void> _pickDate(String key) async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.tryParse(_text[key]!.text) ?? now,
      firstDate: DateTime(1940),
      lastDate: DateTime(now.year + 3),
    );
    if (picked != null) {
      _text[key]!.text = picked.toIso8601String().substring(0, 10);
    }
  }

  Widget _field(FieldSpec f) => switch (f.type) {
        FieldType.toggle => SwitchListTile(
            title: Text(f.label),
            value: _picked[f.key] == true,
            onChanged: (v) => setState(() => _picked[f.key] = v),
          ),
        FieldType.choice => DropdownButtonFormField<String>(
            key: Key('field-${f.key}'),
            initialValue: _picked[f.key] as String?,
            isExpanded: true,
            decoration: InputDecoration(labelText: f.label),
            items: [
              for (final o in f.options.entries)
                DropdownMenuItem(value: o.key, child: Text(o.value)),
            ],
            onChanged: (v) => _picked[f.key] = v,
            validator: (v) =>
                f.required && v == null ? context.l.requiredField : null,
          ),
        _ => TextFormField(
            key: Key('field-${f.key}'),
            controller: _text[f.key],
            enabled: !_busy,
            readOnly: f.type == FieldType.date,
            onTap: f.type == FieldType.date ? () => _pickDate(f.key) : null,
            maxLength: f.maxLength,
            maxLines: f.type == FieldType.multiline ? 5 : 1,
            keyboardType: f.type == FieldType.number
                ? TextInputType.number
                : f.type == FieldType.multiline
                    ? TextInputType.multiline
                    : TextInputType.text,
            decoration:
                InputDecoration(labelText: f.label, counterText: ''),
            validator: (v) => _validate(f, v),
          ),
      };

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(widget.title)),
        body: SafeArea(
          child: Form(
            key: _form,
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (_error != null)
                    MessageBanner(text: _error!, isError: true),
                  for (final f in widget.fields)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: _field(f),
                    ),
                  const SizedBox(height: 8),
                  TactileButton(
                      label: context.l.save,
                      loading: _busy,
                      onPressed: _submit),
                ],
              ),
            ),
          ),
        ),
      );
}
