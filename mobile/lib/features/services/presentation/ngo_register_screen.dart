import 'dart:async';
import 'package:collection/collection.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/symbols.dart';
import '../../../app/app_providers.dart';
import '../../../core/design_system/components.dart';
import '../../../core/design_system/floating_app_bar.dart';
import '../../../core/localization/catalog.dart';
import '../../../core/localization/formatters.dart';
import '../../../data/demo_repository.dart';
import '../../../domain/entities/entity.dart';
import '../../../domain/rules/rules.dart';
import '../ngo/ngo_assets.dart';
import '../ngo/ngo_models.dart';
import '../ngo/ngo_rules.dart';
import '../ngo/ngo_steps.dart';
import '../ngo/ngo_validation.dart';

class NgoRegisterScreen extends ConsumerStatefulWidget {
  const NgoRegisterScreen({super.key, this.draftId, this.review = false});
  final String? draftId;
  final bool review;
  @override
  ConsumerState<NgoRegisterScreen> createState() => _NgoRegisterScreenState();
}

class _NgoRegisterScreenState extends ConsumerState<NgoRegisterScreen> {
  NgoAssets? assets;
  Entity? draft;
  String? loadError;
  String? saveError;
  bool busy = false;
  bool accepted = false;
  bool confirmed = false;
  int step = 0;
  final values = <String, dynamic>{};
  final errors = <String, String>{};
  final controllers = <String, TextEditingController>{};

  List<NgoField> get fields => assets?.contract.fields ?? const [];
  Map<String, dynamic> get flags => assets?.contract.flags ?? const {};
  int get lastFieldStep => ngoWizardSteps.length - 3; // before review
  int get reviewStep => ngoWizardSteps.length - 2;
  int get paymentStep => ngoWizardSteps.length - 1;

  @override
  void initState() {
    super.initState();
    Future.microtask(_bootstrap);
  }

  @override
  void dispose() {
    for (final c in controllers.values) {
      c.dispose();
    }
    super.dispose();
  }

  TextEditingController _controller(String bind, [String text = '']) {
    return controllers.putIfAbsent(
      bind,
      () => TextEditingController(text: text),
    );
  }

  Future<void> _bootstrap() async {
    try {
      final loaded = await NgoAssets.load();
      final repo = ref.read(repositoryProvider);
      final d = widget.draftId == null
          ? await repo.createDraft(
              serviceId: 'SRV-002',
              caseType: 'ngoRegister',
            )
          : repo.get('draft', widget.draftId!);
      if (d == null) throw const DemoFailure('notFound', L.message545);
      if (!mounted) return;
      values
        ..clear()
        ..addAll(Map<String, dynamic>.from(d.object('ngoValues')));
      for (final field in loaded.contract.fields) {
        if (field.widget == 'textfield' ||
            field.widget == 'textarea' ||
            field.widget == 'datepicker') {
          _controller(field.bind, values[field.bind]?.toString() ?? '');
        }
      }
      assets = loaded;
      draft = d;
      step = widget.review
          ? reviewStep
          : d.number('ngoStep').clamp(0, paymentStep);
      accepted = step > 0;
      setState(() {});
    } catch (e) {
      if (mounted) setState(() => loadError = errorMessage(e));
    }
  }

  Future<void> _persist() async {
    if (draft == null || draft!.status != 'draft') return;
    final name = values['ngoName1']?.toString().trim() ?? '';
    final reason = values['ngoReason']?.toString().trim() ?? '';
    final objective = values['ngoObjective']?.toString().trim() ?? '';
    try {
      await ref.read(repositoryProvider).saveDraft(draft!.id, {
        'ngoValues': Map<String, dynamic>.from(values),
        'ngoStep': step,
        'title': name.isEmpty ? L.message083 : name,
        'description': objective.isNotEmpty
            ? objective
            : (reason.isEmpty ? L.message083 : reason),
      });
      if (mounted && saveError != null) setState(() => saveError = null);
    } catch (e) {
      if (mounted) setState(() => saveError = errorMessage(e));
      rethrow;
    }
  }

  void _autosave() => unawaited(_persist().catchError((Object _) {}));

  void _setValue(String bind, dynamic value, {bool cascade = false}) {
    setState(() {
      if (value == null || (value is String && value.isEmpty)) {
        values.remove(bind);
      } else {
        values[bind] = value;
      }
      if (cascade) clearDependents(bind, fields, values);
      errors.remove(bind);
      confirmed = false;
    });
    if (cascade) {
      for (final field in fields) {
        if (field.options?['dependsOn'] == bind) {
          final opts = resolveOptions(
            field: field,
            lookups: assets!.lookups,
            flags: flags,
            values: values,
          );
          applyAutoSelect(
            field: field,
            options: opts,
            flags: flags,
            values: values,
          );
        }
      }
    }
    _autosave();
  }

  bool _validateCurrent() {
    final current = ngoWizardSteps[step];
    if (current.kind == NgoStepKind.intro) {
      if (!accepted) {
        setState(() => saveError = L.message696);
        return false;
      }
      setState(() => saveError = null);
      return true;
    }
    if (current.kind == NgoStepKind.review) {
      if (!confirmed) {
        setState(() => saveError = L.message696);
        return false;
      }
      final nextErrors = validateStepFields(
        fields: fields,
        binds: ngoPayloadBinds,
        flags: flags,
        values: values,
      );
      final extraErrors = validateExtraFieldErrors(values);
      final merged = <String, String>{...nextErrors, ...extraErrors};
      if (merged.isEmpty) {
        setState(() {
          errors.clear();
          saveError = null;
        });
        return true;
      }
      final firstBind = merged.keys.first;
      final firstMsg = merged[firstBind]!;
      final label =
          fields.firstWhereOrNull((f) => f.bind == firstBind)?.label ??
          firstBind;
      final jump = ngoWizardSteps.indexWhere(
        (s) => s.binds.contains(firstBind),
      );
      setState(() {
        errors
          ..clear()
          ..addAll(merged);
        saveError = '$label: $firstMsg';
        if (jump >= 0) step = jump;
      });
      return false;
    }
    if (current.kind == NgoStepKind.payment) return true;
    final nextErrors = validateStepFields(
      fields: fields,
      binds: current.binds,
      flags: flags,
      values: values,
    );
    final extraErrors = validateExtraFieldErrors(values)
      ..removeWhere((k, _) => !current.binds.contains(k));
    setState(() {
      errors
        ..clear()
        ..addAll(nextErrors)
        ..addAll(extraErrors);
      saveError = errors.isEmpty
          ? null
          : (() {
              final bind = errors.keys.first;
              final label =
                  fields.firstWhereOrNull((f) => f.bind == bind)?.label ?? bind;
              return '$label: ${errors[bind]}';
            })();
    });
    return errors.isEmpty;
  }

  Future<void> _next() async {
    if (!_validateCurrent()) return;
    setState(() => busy = true);
    try {
      if (step == reviewStep) {
        setState(() => step = paymentStep);
        await _persist();
        return;
      }
      if (step == paymentStep) {
        await _submit();
        return;
      }
      setState(() => step++);
      await _persist();
    } catch (e) {
      if (mounted) setState(() => saveError = errorMessage(e));
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<void> _back() async {
    if (step == 0 || busy) return;
    setState(() {
      step--;
      confirmed = false;
    });
    await _persist();
  }

  Future<bool> _confirmLeave() async {
    if (!mounted) return true;
    if (draft == null || draft!.status == 'submitted') return true;
    try {
      await _persist();
    } catch (_) {}
    if (!mounted) return false;
    final scheme = Theme.of(context).colorScheme;
    final leave = await showModalBottomSheet<bool>(
      context: context,
      useRootNavigator: true,
      backgroundColor: scheme.surface.withValues(alpha: .97),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 12),
                  decoration: BoxDecoration(
                    color: scheme.outlineVariant,
                    borderRadius: BorderRadius.circular(99),
                  ),
                ),
              ),
              Text(
                L.message772,
                style: Theme.of(
                  ctx,
                ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Text(
                L.message773,
                style: Theme.of(ctx).textTheme.bodyMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 20),
              FilledButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: const Text(L.message774),
              ),
              const SizedBox(height: 8),
              OutlinedButton(
                onPressed: () => Navigator.pop(ctx, true),
                child: const Text(L.message775),
              ),
            ],
          ),
        ),
      ),
    );
    return leave == true;
  }

  Future<void> _pay() async {
    setState(() => busy = true);
    try {
      await _persist();
      final payment = await ref
          .read(repositoryProvider)
          .pay(draft!.id, confirmed: true);
      if (!mounted) return;
      setState(() {
        saveError = payment.status == 'failed' ? L.message202 : null;
      });
    } catch (e) {
      if (mounted) setState(() => saveError = errorMessage(e));
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<void> _submit() async {
    final repo = ref.read(repositoryProvider);
    final paid = repo
        .all('payment')
        .any((p) => p.text('draftId') == draft!.id && p.status == 'success');
    if (!paid) {
      setState(() => saveError = L.message760);
      return;
    }
    setState(() => busy = true);
    try {
      await _persist();
      final c = await repo.submitDraft(draft!.id, confirmed: true);
      if (mounted) {
        context.go('/services/SRV-002/receipt?caseId=${c.id}');
      }
    } catch (e) {
      if (mounted) setState(() => saveError = errorMessage(e));
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  String _displayValue(String bind) {
    final v = values[bind];
    if (v == null) return '—';
    if (v is Map) {
      final ref = NgoCodeRef.fromJson(Map<String, dynamic>.from(v));
      final match = assets!.lookups.categories
          .where((c) => c.group == ref.group && c.code == ref.code)
          .firstOrNull;
      return match?.title ?? ref.code;
    }
    if (v is List) {
      return v
          .whereType<Map>()
          .map((e) {
            final ref = NgoCodeRef.fromJson(Map<String, dynamic>.from(e));
            return assets!.lookups.categories
                    .where((c) => c.group == ref.group && c.code == ref.code)
                    .firstOrNull
                    ?.title ??
                ref.code;
          })
          .join('، ');
    }
    if (bind == 'activityDistrict' ||
        bind == 'activityCity' ||
        bind == 'activityProvince' ||
        bind == 'country') {
      final geo = assets!.lookups.geo
          .where((g) => g.code == v.toString())
          .firstOrNull;
      return geo?.name ?? v.toString();
    }
    return v.toString();
  }

  String _labelFor(NgoField field) {
    final raw = field.label?.trim();
    if (raw != null && raw.isNotEmpty) return raw;
    return fallbackLabel(field.bind);
  }

  Future<void> _pickOption({
    required NgoField field,
    required List<NgoOption> options,
    required bool multi,
  }) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (context) {
        return _NgoOptionPickerSheet(
          field: field,
          options: options,
          multi: multi,
          values: values,
          onSingleSelect: (opt) {
            _setValue(
              field.bind,
              opt.ref?.toJson() ?? opt.value,
              cascade: true,
            );
            Navigator.pop(context);
          },
          onMultiToggle: (opt) {
            final list = List<Map<String, dynamic>>.from(
              ((values[field.bind] as List?) ?? const []).whereType<Map>().map(
                (e) => Map<String, dynamic>.from(e),
              ),
            );
            final ref = opt.ref!;
            final idx = list.indexWhere((e) => NgoCodeRef.fromJson(e) == ref);
            if (idx >= 0) {
              list.removeAt(idx);
            } else {
              list.add(ref.toJson());
            }
            _setValue(field.bind, list);
          },
        );
      },
    );
  }

  Widget _buildField(NgoField field) {
    if (!isVisible(field, flags, values) || !isEditable(field, flags, values)) {
      return const SizedBox.shrink();
    }
    final label = '${_labelFor(field)}${field.required ? ' *' : ''}';
    final error = errors[field.bind];
    switch (field.widget) {
      case 'textarea':
      case 'textfield':
      case 'datepicker':
        final lines = field.widget == 'textarea' ? 4 : 1;
        final controller = _controller(
          field.bind,
          values[field.bind]?.toString() ?? '',
        );
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: TextFormField(
            key: Key('ngo-field-${field.bind}'),
            controller: controller,
            maxLines: lines,
            keyboardType:
                field.validators.any((v) => (v as Map)['type'] == 'number')
                ? TextInputType.number
                : TextInputType.text,
            decoration: InputDecoration(
              labelText: label,
              errorText: error,
              alignLabelWithHint: true,
            ),
            onChanged: (v) {
              values[field.bind] = v;
              errors.remove(field.bind);
              confirmed = false;
              _autosave();
            },
          ),
        );
      case 'dropdown':
        final opts = resolveOptions(
          field: field,
          lookups: assets!.lookups,
          flags: flags,
          values: values,
        );
        applyAutoSelect(
          field: field,
          options: opts,
          flags: flags,
          values: values,
        );
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: InputDecorator(
            decoration: InputDecoration(labelText: label, errorText: error),
            child: InkWell(
              key: Key('ngo-field-${field.bind}'),
              onTap: opts.isEmpty
                  ? null
                  : () =>
                        _pickOption(field: field, options: opts, multi: false),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        values.containsKey(field.bind)
                            ? _displayValue(field.bind)
                            : L.message755,
                      ),
                    ),
                    const Icon(Symbols.expand_more_rounded),
                  ],
                ),
              ),
            ),
          ),
        );
      case 'checkbox-group':
        final opts = resolveOptions(
          field: field,
          lookups: assets!.lookups,
          flags: flags,
          values: values,
        );
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(label, style: Theme.of(context).textTheme.titleSmall),
              if (error != null)
                Text(
                  error,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              OutlinedButton.icon(
                key: Key('ngo-field-${field.bind}'),
                onPressed: () =>
                    _pickOption(field: field, options: opts, multi: true),
                icon: const Icon(Symbols.checklist_rounded),
                label: Text(
                  values[field.bind] is List &&
                          (values[field.bind] as List).isNotEmpty
                      ? _displayValue(field.bind)
                      : L.message755,
                ),
              ),
            ],
          ),
        );
      default:
        return const SizedBox.shrink();
    }
  }

  Widget _stepBody(DemoRepository repo) {
    final current = ngoWizardSteps[step];
    switch (current.kind) {
      case NgoStepKind.intro:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const DemoLabel(text: L.message744),
            const SizedBox(height: 16),
            CheckboxListTile(
              key: const Key('ngo-accept'),
              contentPadding: EdgeInsets.zero,
              title: const Text(L.message771),
              value: accepted,
              onChanged: (v) => setState(() => accepted = v ?? false),
            ),
          ],
        );
      case NgoStepKind.fields:
        final byBind = {for (final f in fields) f.bind: f};
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final bind in current.binds)
              if (byBind[bind] != null) _buildField(byBind[bind]!),
          ],
        );
      case NgoStepKind.review:
        final shown = fields.where(
          (f) =>
              ngoPayloadBinds.contains(f.bind) &&
              isVisible(f, flags, values) &&
              values.containsKey(f.bind),
        );
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final f in shown)
              KeyValue(_labelFor(f), _displayValue(f.bind)),
            CheckboxListTile(
              key: const Key('confirm-draft'),
              contentPadding: EdgeInsets.zero,
              title: const Text(L.message577),
              value: confirmed,
              onChanged: busy ? null : (v) => setState(() => confirmed = v!),
            ),
          ],
        );
      case NgoStepKind.payment:
        final service = repo.get('service', 'SRV-002')!;
        final success = repo
            .all('payment')
            .where(
              (p) => p.text('draftId') == draft!.id && p.status == 'success',
            )
            .firstOrNull;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            KeyValue(L.message195, service.title),
            KeyValue(L.message196, L.message190(fa(service.number('fee')))),
            if (success != null) ...[
              const DemoLabel(text: L.message761),
              KeyValue(L.message199, fa(success.text('receiptNumber'))),
            ] else ...[
              const DemoLabel(text: L.message760),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text(L.message197),
                value: repo.settings.flag('paymentFails'),
                onChanged: (v) => repo.configure({'paymentFails': v}),
              ),
              FilledButton(
                key: const Key('ngo-pay'),
                onPressed: busy ? null : _pay,
                child: Text(busy ? L.message203 : L.message204),
              ),
            ],
          ],
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final repo = ref.watch(repositoryProvider);
    if (loadError != null) {
      return PageFrame(
        title: L.message083,
        children: [
          DemoLabel(text: loadError!),
          FilledButton(
            onPressed: () {
              setState(() => loadError = null);
              _bootstrap();
            },
            child: const Text(L.message012),
          ),
        ],
      );
    }
    if (assets == null || draft == null) {
      return const Center(child: CircularProgressIndicator());
    }
    final current = repo.get('draft', draft!.id) ?? draft!;
    if (current.status == 'submitted') {
      return PageFrame(
        title: L.message549,
        children: [
          FilledButton(
            onPressed: () => context.go('/inbox/${current.text('caseId')}'),
            child: const Text(L.message550),
          ),
        ],
      );
    }
    final stepDef = ngoWizardSteps[step];
    final paid = repo
        .all('payment')
        .any((p) => p.text('draftId') == draft!.id && p.status == 'success');
    final primaryLabel = step == paymentStep
        ? (paid ? L.message762 : L.message760)
        : step == reviewStep
        ? L.message770
        : L.message579;
    final canPrimary =
        !busy && (step != paymentStep || paid) && (step != 0 || accepted);
    final appBarClearance = FloatingAppBarInset.of(context);
    return DetailLeaveGuard(
      onWillLeave: _confirmLeave,
      child: Column(
        children: [
          Expanded(
            child: SafeArea(
              top: appBarClearance == 0,
              bottom: false,
              child: Align(
                alignment: Alignment.topCenter,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 840),
                  child: ListView(
                    padding: EdgeInsetsDirectional.fromSTEB(
                      16,
                      20 + appBarClearance,
                      16,
                      24,
                    ),
                    children: [
                      Text(
                        L.message083,
                        style: Theme.of(context).textTheme.headlineSmall
                            ?.copyWith(fontWeight: FontWeight.bold),
                      ),
                      Text(
                        L.message563(
                          fa(step + 1),
                          fa(ngoWizardSteps.length),
                          stepDef.title,
                        ),
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 16),
                      LinearProgressIndicator(
                        value: (step + 1) / ngoWizardSteps.length,
                      ),
                      const SizedBox(height: 16),
                      if (saveError != null) ...[
                        DemoLabel(danger: true, text: saveError!),
                        const SizedBox(height: 12),
                      ],
                      _stepBody(repo),
                      if (step > 0) ...[
                        const SizedBox(height: 16),
                        OutlinedButton(
                          onPressed: busy ? null : _back,
                          child: const Text(L.message582),
                        ),
                      ],
                      const SizedBox(height: 8),
                      TextButton(
                        onPressed: busy
                            ? null
                            : () async {
                                try {
                                  await _persist();
                                  if (context.mounted) {
                                    context.go('/inbox?tab=drafts');
                                  }
                                } catch (_) {}
                              },
                        child: const Text(L.message583),
                      ),
                      const Text(L.message587),
                      const SizedBox(height: 16),
                      const AssistantAskCta(
                        intent: 'fill_form',
                        contextId: 'SRV-002',
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          StickyCtaBar(
            helper: step == paymentStep && !paid
                ? Text(
                    L.message760,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  )
                : null,
            primary: FilledButton(
              key: Key(
                step == paymentStep && paid ? 'submit-draft' : 'next-step',
              ),
              onPressed: canPrimary ? _next : null,
              child: Text(busy ? L.message580 : primaryLabel),
            ),
          ),
        ],
      ),
    );
  }
}

/// Owns the search [TextEditingController] so it is disposed only after the
/// modal route is fully removed (after exit animation), not when the sheet
/// future completes.
class _NgoOptionPickerSheet extends StatefulWidget {
  const _NgoOptionPickerSheet({
    required this.field,
    required this.options,
    required this.multi,
    required this.values,
    required this.onSingleSelect,
    required this.onMultiToggle,
  });

  final NgoField field;
  final List<NgoOption> options;
  final bool multi;
  final Map<String, dynamic> values;
  final void Function(NgoOption opt) onSingleSelect;
  final void Function(NgoOption opt) onMultiToggle;

  @override
  State<_NgoOptionPickerSheet> createState() => _NgoOptionPickerSheetState();
}

class _NgoOptionPickerSheetState extends State<_NgoOptionPickerSheet> {
  late final TextEditingController query;
  late List<NgoOption> filtered;

  @override
  void initState() {
    super.initState();
    query = TextEditingController();
    filtered = List<NgoOption>.from(widget.options);
  }

  @override
  void dispose() {
    query.dispose();
    super.dispose();
  }

  bool _isSelected(NgoOption opt) {
    final bind = widget.field.bind;
    if (widget.multi) {
      return (widget.values[bind] as List? ?? const []).whereType<Map>().any(
        (e) => NgoCodeRef.fromJson(Map<String, dynamic>.from(e)) == opt.ref,
      );
    }
    if (widget.field.options?['source'] == 'GeoPos') {
      return widget.values[bind] == opt.value;
    }
    return widget.values[bind] is Map &&
        NgoCodeRef.fromJson(
              Map<String, dynamic>.from(widget.values[bind] as Map),
            ) ==
            opt.ref;
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SizedBox(
        height: MediaQuery.sizeOf(context).height * 0.7,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: TextField(
                controller: query,
                decoration: const InputDecoration(
                  prefixIcon: Icon(Symbols.search_rounded),
                  hintText: L.message754,
                ),
                onChanged: (q) {
                  final needle = q.trim();
                  setState(() {
                    filtered = widget.options
                        .where(
                          (o) =>
                              needle.isEmpty ||
                              o.label.contains(needle) ||
                              o.value.contains(needle),
                        )
                        .toList();
                  });
                },
              ),
            ),
            Expanded(
              child: ListView.builder(
                itemCount: filtered.length,
                itemBuilder: (context, i) {
                  final opt = filtered[i];
                  final selected = _isSelected(opt);
                  return ListTile(
                    title: Text(opt.label),
                    trailing: selected
                        ? const Icon(Symbols.check_rounded)
                        : null,
                    onTap: () {
                      if (widget.multi) {
                        widget.onMultiToggle(opt);
                        setState(() {});
                      } else {
                        widget.onSingleSelect(opt);
                      }
                    },
                  );
                },
              ),
            ),
            if (widget.multi)
              Padding(
                padding: const EdgeInsets.all(16),
                child: FilledButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text(L.message710),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
