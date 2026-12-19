import '../../../core/localization/catalog.dart';
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../app/app_providers.dart';
import '../../../core/design_system/components.dart';
import '../../../core/design_system/floating_app_bar.dart';
import '../../../core/localization/formatters.dart';
import '../../../data/demo_repository.dart';
import '../../../domain/entities/entity.dart';
import '../../../domain/rules/rules.dart';

const issueCategories = {
  'waste_collection': L.message046,
  'lighting': L.message117,
  'road': L.message118,
  'obstruction': L.message543,
  'green_space': L.message050,
  'other': L.message544,
};

class ApplicationScreen extends ConsumerStatefulWidget {
  const ApplicationScreen({
    super.key,
    this.serviceId = 'SRV-002',
    this.draftId,
    this.caseType = 'serviceApplication',
    this.review = false,
    this.prefillTitle = '',
  });
  final String serviceId, caseType, prefillTitle;
  final String? draftId;
  final bool review;
  @override
  ConsumerState<ApplicationScreen> createState() => _ApplicationScreenState();
}

class _ApplicationScreenState extends ConsumerState<ApplicationScreen> {
  final form = GlobalKey<FormState>();
  final title = TextEditingController(),
      description = TextEditingController(),
      location = TextEditingController();
  final focusNodes = <String, FocusNode>{
    for (final id in ['title', 'description', 'location']) id: FocusNode(),
  };
  Entity? draft;
  String? loadError, saveError;
  bool busy = false,
      conditions = false,
      confirmed = false,
      incidentConfirmed = false;
  int step = 0;
  String region = '', category = 'waste_collection';
  double mapX = .5, mapY = .5;
  bool get issue =>
      widget.caseType == 'localIssue' ||
      draft?.text('caseType') == 'localIssue';
  int get last => issue ? 4 : 3;
  @override
  void initState() {
    super.initState();
    Future.microtask(_load);
  }

  Future<void> _load() async {
    try {
      final repo = ref.read(repositoryProvider);
      final d = widget.draftId == null
          ? await repo.createDraft(
              serviceId: widget.serviceId,
              caseType: widget.caseType,
              values: {'title': widget.prefillTitle},
            )
          : repo.get('draft', widget.draftId!);
      if (d == null) throw const DemoFailure('notFound', L.message545);
      if (!mounted) return;
      title.text = d.title;
      description.text = d.text('description');
      location.text = d.text('location');
      region = d.regionId;
      category = d.text('category', 'waste_collection');
      mapX = d.decimal('mapX', .5);
      mapY = d.decimal('mapY', .5);
      draft = d;
      step = widget.review ? last : d.number('step').clamp(0, last);
      conditions = step > 0;
      setState(() {});
    } catch (e) {
      if (mounted) setState(() => loadError = errorMessage(e));
    }
  }

  Map<String, dynamic> get values => {
    'title': title.text,
    'description': description.text,
    'location': location.text,
    'regionId': region,
    'category': category,
    'step': step,
    'mapX': mapX,
    'mapY': mapY,
  };
  Future<void> _save() async {
    if (draft == null || draft!.status != 'draft') return;
    try {
      await ref.read(repositoryProvider).saveDraft(draft!.id, values);
      if (mounted && saveError != null) setState(() => saveError = null);
    } catch (e) {
      if (mounted) setState(() => saveError = errorMessage(e));
      rethrow;
    }
  }

  void _autosave() {
    confirmed = false;
    unawaited(_save().catchError((Object _) {}));
  }

  @override
  void dispose() {
    for (final node in focusNodes.values) {
      node.dispose();
    }
    title.dispose();
    description.dispose();
    location.dispose();
    super.dispose();
  }

  Widget field(String id, TextEditingController controller, {int lines = 1}) {
    final repo = ref.read(repositoryProvider);
    final schema = repo.get('schema', draft!.text('schemaId'))!;
    final data = Map<String, dynamic>.from(
      schema.items('fields').firstWhere((f) => (f as Map)['id'] == id) as Map,
    );
    final definition = Entity('field', id, data);
    return TextFormField(
      key: Key('field-$id'),
      focusNode: focusNodes[id],
      controller: controller,
      maxLines: lines,
      maxLength: definition.number('max', 1000),
      decoration: InputDecoration(
        labelText: '${definition.text('label')} *',
        counterText:
            '${fa(controller.text.characters.length)} / ${fa(definition.number('max', 1000))}',
        alignLabelWithHint: true,
      ),
      validator: (value) => validateField(definition, value ?? ''),
      onChanged: (_) => _autosave(),
    );
  }

  Widget regionField(DemoRepository repo) => DropdownButtonFormField<String>(
    initialValue: region,
    isExpanded: true,
    decoration: const InputDecoration(labelText: L.message546),
    items: repo
        .all('region')
        .where((e) => e.text('level') == 'urbanDistrict')
        .map((e) => DropdownMenuItem(value: e.id, child: Text(e.title)))
        .toList(),
    onChanged: (v) {
      setState(() => region = v!);
      _autosave();
    },
  );
  Future<void> next() async {
    final invalid = form.currentState?.validateGranularly() ?? {};
    if (invalid.isNotEmpty) {
      final first = invalid.first;
      final input = first.widget;
      if (input is TextFormField) {
        final id = (input.key as ValueKey<String>).value.substring(
          'field-'.length,
        );
        focusNodes[id]?.requestFocus();
      }
      await Scrollable.ensureVisible(
        first.context,
        alignment: .25,
        duration: Duration.zero,
      );
      return;
    }
    if (step == 0 && !conditions && !issue) return;
    setState(() => busy = true);
    try {
      await _save();
      if (!mounted) return;
      setState(() => step++);
      await _save();
    } catch (_) {
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<void> submit() async {
    setState(() => busy = true);
    try {
      await _save();
      final repo = ref.read(repositoryProvider);
      final current = repo.get('draft', draft!.id)!;
      final errors = repo.draftErrors(current);
      if (errors.isNotEmpty) {
        if (mounted) setState(() => saveError = errors.values.first);
        return;
      }
      final c = await repo.submitDraft(
        draft!.id,
        confirmed: confirmed,
        incidentConfirmed: incidentConfirmed,
      );
      if (mounted) {
        context.go(
          '/services/${current.text('serviceId')}/receipt?caseId=${c.id}',
        );
      }
    } catch (e) {
      if (mounted) setState(() => saveError = errorMessage(e));
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final repo = ref.watch(repositoryProvider);
    if (loadError != null) {
      return PageFrame(
        title: L.message547,
        children: [
          DemoLabel(text: loadError!),
          FilledButton(
            onPressed: () {
              setState(() => loadError = null);
              _load();
            },
            child: const Text(L.message012),
          ),
        ],
      );
    }
    if (draft == null) return const Center(child: CircularProgressIndicator());
    final current = repo.get('draft', draft!.id);
    if (current == null) {
      return const PageFrame(title: L.message548, children: [EmptyState()]);
    }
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
    if (current.status == 'cancelled') {
      return const PageFrame(title: L.message551, children: [EmptyState()]);
    }
    final isIncident = current.text('caseType') == 'incidentDemo';
    final labels = issue
        ? [L.message552, L.message553, L.message554, L.message257, L.message555]
        : [L.message556, L.message557, L.message558, L.message559];
    final titleText = issue
        ? L.message173
        : isIncident
        ? L.message560
        : current.text('caseType') == 'suggestion'
        ? L.message561
        : L.message562;
    final canNext = !(busy || (!issue && step == 0 && !conditions));
    final canSubmit =
        !(busy || !confirmed || (isIncident && !incidentConfirmed));
    final primary = step < last
        ? FilledButton(
            key: const Key('next-step'),
            onPressed: canNext ? next : null,
            child: const Text(L.message579),
          )
        : FilledButton(
            key: const Key('submit-draft'),
            onPressed: canSubmit ? submit : null,
            child: Text(busy ? L.message580 : L.message581),
          );
    final appBarClearance = FloatingAppBarInset.of(context);
    return Column(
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
                      titleText,
                      style: Theme.of(context).textTheme.headlineSmall
                          ?.copyWith(fontWeight: FontWeight.bold),
                    ),
                    Text(
                      L.message563(fa(step + 1), fa(last + 1), labels[step]),
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 16),
                    LinearProgressIndicator(value: (step + 1) / (last + 1)),
                    const SizedBox(height: 16),
                    if (current.text('caseType') == 'suggestion') ...[
                      const SizedBox(height: 12),
                      const DemoLabel(text: L.message565),
                    ],
                    if (saveError != null) ...[
                      const SizedBox(height: 12),
                      DemoLabel(danger: true, text: saveError!),
                    ],
                    const SizedBox(height: 12),
                    Form(
                      key: form,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          if (step == 0) ...[
                            if (issue)
                              DropdownButtonFormField<String>(
                                initialValue: category,
                                decoration: const InputDecoration(
                                  labelText: L.message566,
                                ),
                                items: issueCategories.entries
                                    .map(
                                      (e) => DropdownMenuItem(
                                        value: e.key,
                                        child: Text(e.value),
                                      ),
                                    )
                                    .toList(),
                                onChanged: (v) {
                                  setState(() => category = v!);
                                  _autosave();
                                },
                              ),
                            const SizedBox(height: 16),
                            field('title', title),
                            if (!issue)
                              CheckboxListTile(
                                contentPadding: EdgeInsets.zero,
                                title: const Text(L.message567),
                                value: conditions,
                                onChanged: (v) =>
                                    setState(() => conditions = v!),
                              ),
                          ],
                          if (issue && step == 1) ...[
                            regionField(repo),
                            const SizedBox(height: 16),
                            field('location', location, lines: 2),
                            const DemoLabel(text: L.message568),
                            const SizedBox(height: 12),
                            LayoutBuilder(
                              builder: (context, c) => GestureDetector(
                                onTapDown: (details) {
                                  setState(() {
                                    mapX =
                                        (details.localPosition.dx / c.maxWidth)
                                            .clamp(0, 1);
                                    mapY = (details.localPosition.dy / 180)
                                        .clamp(0, 1);
                                  });
                                  _autosave();
                                },
                                child: Semantics(
                                  label: L.message569,
                                  child: Container(
                                    height: 180,
                                    decoration: BoxDecoration(
                                      color: Theme.of(
                                        context,
                                      ).colorScheme.secondaryContainer,
                                      borderRadius: BorderRadius.circular(16),
                                    ),
                                    child: Align(
                                      alignment: Alignment(
                                        mapX * 2 - 1,
                                        mapY * 2 - 1,
                                      ),
                                      child: const Icon(
                                        Symbols.location_on_rounded,
                                        size: 40,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                          if ((!issue && step == 1) ||
                              (issue && step == 2)) ...[
                            field('description', description, lines: 5),
                          ],
                          if ((!issue && step == 2) ||
                              (issue && step == 2)) ...[
                            if (!issue) regionField(repo),
                            const SizedBox(height: 16),
                            OutlinedButton.icon(
                              onPressed: () => runAction(
                                context,
                                () => repo.addSampleAttachment(current.id),
                              ),
                              icon: const Icon(Symbols.attach_file_rounded),
                              label: const Text(L.message570),
                            ),
                            for (final id in current.items('attachments'))
                              InfoCard(
                                title:
                                    repo
                                        .get('attachment', id as String)
                                        ?.title ??
                                    L.message292,
                                icon: Symbols.image_rounded,
                                child: Column(
                                  children: [
                                    Image.asset(
                                      'assets/illustrations/neighborhood.png',
                                      height: 100,
                                      semanticLabel: L.message571,
                                    ),
                                    TextButton(
                                      onPressed: () => runAction(
                                        context,
                                        () => repo.saveDraft(current.id, {
                                          'attachments': [],
                                        }),
                                      ),
                                      child: const Text(L.message572),
                                    ),
                                  ],
                                ),
                              ),
                          ],
                          if (issue && step == 3) ...[
                            InfoCard(
                              title: L.message573(
                                repo.name(
                                  'authority',
                                  repo.routing(current).authorityId,
                                ),
                              ),
                              subtitle: repo.routing(current).explanation,
                              icon: Symbols.account_balance_rounded,
                            ),
                            const SizedBox(height: 12),
                            const DemoLabel(text: L.message574),
                          ],
                          if (step == last) ...[
                            KeyValue(L.message511, title.text),
                            KeyValue(L.message255, description.text),
                            KeyValue(L.message280, repo.name('region', region)),
                            if (issue) KeyValue(L.message281, location.text),
                            KeyValue(
                              L.message257,
                              repo.name(
                                'authority',
                                issue
                                    ? repo.routing(current).authorityId
                                    : repo
                                          .get(
                                            'service',
                                            current.text('serviceId'),
                                          )!
                                          .text('authorityId'),
                              ),
                            ),
                            KeyValue(
                              L.message575,
                              fa(current.items('attachments').length),
                            ),
                            if (repo
                                    .get('service', current.text('serviceId'))!
                                    .number('fee') >
                                0)
                              OutlinedButton.icon(
                                onPressed: () =>
                                    context.push('/payments/${current.id}'),
                                icon: const Icon(Symbols.receipt_long_rounded),
                                label: const Text(L.message576),
                              ),
                            CheckboxListTile(
                              key: const Key('confirm-draft'),
                              contentPadding: EdgeInsets.zero,
                              title: const Text(L.message577),
                              value: confirmed,
                              onChanged: busy
                                  ? null
                                  : (v) => setState(() => confirmed = v!),
                            ),
                            if (isIncident)
                              CheckboxListTile(
                                contentPadding: EdgeInsets.zero,
                                title: const Text(L.message578),
                                value: incidentConfirmed,
                                onChanged: (v) =>
                                    setState(() => incidentConfirmed = v!),
                              ),
                          ],
                        ],
                      ),
                    ),
                    if (step > 0)
                      OutlinedButton(
                        onPressed: busy
                            ? null
                            : () {
                                setState(() => step--);
                                _autosave();
                              },
                        child: const Text(L.message582),
                      ),
                    TextButton(
                      onPressed: busy
                          ? null
                          : () async {
                              try {
                                await _save();
                                if (context.mounted) {
                                  context.go('/inbox?tab=drafts');
                                }
                              } catch (_) {}
                            },
                      child: const Text(L.message583),
                    ),
                    TextButton(
                      onPressed: busy
                          ? null
                          : () async {
                              final yes = await confirmAction(
                                context,
                                L.message584,
                                L.message585,
                              );
                              if (yes && context.mounted) {
                                await runAction(
                                  context,
                                  () => repo.discardDraft(
                                    current.id,
                                    confirmed: true,
                                  ),
                                );
                                if (context.mounted) context.go('/inbox');
                              }
                            },
                      child: const Text(L.message586),
                    ),
                    const Text(L.message587),
                    const SizedBox(height: 16),
                    AssistantAskCta(
                      intent: 'fill_form',
                      contextId: current.text('serviceId').isNotEmpty
                          ? current.text('serviceId')
                          : widget.serviceId,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        StickyCtaBar(
          helper: step == last && !canSubmit && !busy
              ? Text(
                  L.message689,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                )
              : null,
          primary: primary,
        ),
      ],
    );
  }
}
