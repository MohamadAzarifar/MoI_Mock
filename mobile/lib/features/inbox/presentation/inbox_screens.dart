import '../../../core/localization/catalog.dart';
import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:go_router/go_router.dart';
import '../../../app/navigation.dart';
import '../../../core/design_system/components.dart';
import '../../../core/design_system/theme.dart';
import '../../../core/localization/formatters.dart';
import '../../../data/demo_repository.dart';
import '../../../domain/rules/rules.dart';

class InboxScreen extends StatefulWidget {
  const InboxScreen({super.key, this.initialTab = 'all'});
  final String initialTab;
  @override
  State<InboxScreen> createState() => _InboxScreenState();
}

class _InboxScreenState extends State<InboxScreen> {
  late String tab = widget.initialTab;
  String query = '', kind = 'all';
  bool newest = true;
  @override
  void didUpdateWidget(covariant InboxScreen old) {
    super.didUpdateWidget(old);
    if (old.initialTab != widget.initialTab) tab = widget.initialTab;
  }

  int get filterCount => kind == 'all' ? 0 : 1;

  void _openFilters(BuildContext context) {
    var draftKind = kind;
    showFilterSheet(
      context: context,
      title: L.message682,
      onReset: () => setState(() => kind = 'all'),
      onApply: () => setState(() => kind = draftKind),
      children: [
        StatefulBuilder(
          builder: (context, setSheet) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                L.message715,
                style: Theme.of(
                  context,
                ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: Brand.spaceSm),
              ChoiceStrip(
                values: const {
                  'all': L.message268,
                  'serviceApplication': L.message038,
                  'localIssue': L.message269,
                  'suggestion': L.message270,
                  'incidentDemo': L.message271,
                  'assistedApplication': L.message272,
                },
                selected: draftKind,
                onSelect: (v) => setSheet(() => draftKind = v),
              ),
            ],
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) => RepositoryGate(
    kind: 'case',
    builder: (repo) {
      final items = repo.myCases
          .where(
            (e) =>
                (tab == 'all' ||
                    tab == 'active' &&
                        [
                          'submitted',
                          'routed',
                          'underReview',
                        ].contains(e.status) ||
                    tab == 'actionRequired' && e.status == tab ||
                    tab == 'closed' &&
                        [
                          'resolved',
                          'closed',
                          'cancelled',
                        ].contains(e.status)) &&
                (kind == 'all' || e.text('caseType') == kind) &&
                normalizePersian(
                  '${e.id} ${e.title}',
                ).contains(normalizePersian(query)),
          )
          .toList();
      if (!newest) {
        items.sort(
          (a, b) => a.text('updatedAt').compareTo(b.text('updatedAt')),
        );
      }
      final drafts = repo
          .all('draft')
          .where(
            (e) =>
                e.status == 'draft' &&
                normalizePersian(
                  '${e.id} ${e.title}',
                ).contains(normalizePersian(query)),
          )
          .toList();
      final kindLabels = const {
        'serviceApplication': L.message038,
        'localIssue': L.message269,
        'suggestion': L.message270,
        'incidentDemo': L.message271,
        'assistedApplication': L.message272,
      };
      final activeChips = <(String, VoidCallback)>[
        if (kind != 'all')
          (kindLabels[kind]!, () => setState(() => kind = 'all')),
      ];
      return PageFrame(
        texture: PageTextureKind.noise,
        title: L.message262,
        subtitle: L.message263,
        children: [
          Wrap(
            spacing: 8,
            children: [
              OutlinedButton.icon(
                onPressed: () => context.push('/appointments'),
                icon: const Icon(Symbols.calendar_month_rounded),
                label: const Text(L.message264),
              ),
              OutlinedButton.icon(
                onPressed: () => context.openRoute('/wallet'),
                icon: const Icon(Symbols.receipt_long_rounded),
                label: const Text(L.message265),
              ),
            ],
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              FacetSection(
                label: L.message051,
                values: const {
                  'all': L.message215,
                  'active': L.message266,
                  'actionRequired': L.message023,
                  'closed': L.message025,
                  'drafts': L.message267,
                },
                selected: tab,
                onSelect: (v) => setState(() => tab = v),
              ),
              const SizedBox(height: Brand.spaceMd),
              SearchFilterBar(
                searchHint: L.message009,
                filterCount: filterCount,
                onSearchChanged: (v) => setState(() => query = v),
                onFilterPressed: () => _openFilters(context),
              ),
              if (activeChips.isNotEmpty) ...[
                const SizedBox(height: Brand.spaceMd),
                ActiveFilterChips(chips: activeChips),
              ],
              if (tab != 'drafts') ...[
                const SizedBox(height: Brand.spaceMd),
                Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: SortButton(
                    values: const {
                      'newest': L.message273,
                      'oldest': L.message691,
                    },
                    selected: newest ? 'newest' : 'oldest',
                    onSelected: (v) => setState(() => newest = v == 'newest'),
                  ),
                ),
              ],
            ],
          ),
          if (tab == 'drafts') ...[
            if (drafts.isEmpty) const EmptyState(message: L.message274),
            for (final d in drafts)
              DraftCard(
                title: d.title.isEmpty ? L.message275 : d.title,
                subtitle: displayDate(d.text('updatedAt'), time: true),
                onTap: () => context.push(
                  '/services/${d.text('serviceId')}/apply?draftId=${d.id}',
                ),
              ),
          ] else ...[
            if (items.isEmpty) const EmptyState(message: L.message276),
            ...items.map(CaseCard.new),
          ],
        ],
      );
    },
  );
}

class CaseDetailScreen extends StatefulWidget {
  const CaseDetailScreen(this.id, {super.key});
  final String id;
  @override
  State<CaseDetailScreen> createState() => _CaseDetailScreenState();
}

class _CaseDetailScreenState extends State<CaseDetailScreen> {
  final supplement = TextEditingController(), comment = TextEditingController();
  final form = GlobalKey<FormState>();
  int rating = 5;
  bool busy = false;
  @override
  void dispose() {
    supplement.dispose();
    comment.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => RepositoryGate(
    kind: 'case',
    builder: (repo) {
      final c = repo.caseById(widget.id);
      if (c == null) {
        return const PageFrame(
          title: L.message277,
          children: [EmptyState(message: L.message278)],
        );
      }
      final feedback = repo
          .all('feedback')
          .where((e) => e.text('caseId') == c.id)
          .firstOrNull;
      final events = repo.timeline(c.id);
      return PageFrame(
        title: c.title,
        subtitle: fa(c.id),
        assistant: false,
        children: [
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: StatusChip(c.status),
          ),
          KeyValue(L.message279, repo.name('authority', c.text('authorityId'))),
          KeyValue(L.message280, repo.name('region', c.regionId)),
          KeyValue(L.message255, c.text('description')),
          if (c.text('location').isNotEmpty)
            KeyValue(L.message281, c.text('location')),
          KeyValue(L.message282, displayDate(c.text('updatedAt'), time: true)),
          if (c.status == 'actionRequired')
            InfoCard(
              title: L.message283,
              subtitle: c.text('actionDescription'),
              icon: Symbols.error_rounded,
              color:
                  (Theme.of(context).extension<BrandTokens>() ??
                          BrandTokens.light)
                      .warningText,
              borderColor:
                  (Theme.of(context).extension<BrandTokens>() ??
                          BrandTokens.light)
                      .warningText
                      .withValues(alpha: .45),
              child: Form(
                key: form,
                child: Column(
                  children: [
                    TextFormField(
                      key: const Key('supplement'),
                      controller: supplement,
                      maxLines: 3,
                      decoration: const InputDecoration(
                        labelText: L.message284,
                      ),
                      validator: (v) =>
                          (v ?? '').trim().length < 10 ? L.message285 : null,
                    ),
                    const SizedBox(height: 12),
                    FilledButton(
                      onPressed: busy
                          ? null
                          : () async {
                              if (!form.currentState!.validate()) return;
                              setState(() => busy = true);
                              await runAction(
                                context,
                                () => repo.provideInformation(
                                  c.id,
                                  supplement.text,
                                ),
                                success: L.message286,
                              );
                              if (mounted) setState(() => busy = false);
                            },
                      child: const Text(L.message287),
                    ),
                  ],
                ),
              ),
            ),
          if (c.text('supplement').isNotEmpty)
            KeyValue(L.message288, c.text('supplement')),
          const SectionTitle(L.message289),
          for (var i = 0; i < events.length; i++)
            TimelineEventCard(
              title: statusLabel(events[i].status),
              subtitle:
                  '${events[i].text('message')}\n${displayDate(events[i].text('occurredAt'), time: true)}\n${repo.name('authority', events[i].text('authorityId'))}',
              isFirst: i == 0,
              isLast: i == events.length - 1,
              accent: events[i].status == 'actionRequired'
                  ? (Theme.of(context).extension<BrandTokens>() ??
                            BrandTokens.light)
                        .warningText
                  : events[i].status == 'resolved'
                  ? Brand.success
                  : null,
            ),
          const SectionTitle(L.message290),
          if (c.items('attachments').isEmpty) const Text(L.message291),
          for (final attachment in c.items('attachments'))
            InfoCard(
              title:
                  repo.get('attachment', attachment as String)?.title ??
                  L.message292,
              child: Image.asset(
                'assets/illustrations/neighborhood.png',
                height: 120,
                semanticLabel: L.message293,
              ),
            ),
          for (final payment
              in repo.all('payment').where((p) => p.text('caseId') == c.id))
            InfoCard(
              title: L.message294(statusLabel(payment.status)),
              subtitle: fa(payment.text('receiptNumber')),
              onTap: () => context.push('/payments/${payment.text('draftId')}'),
            ),
          if (c.number('fee') > 0 && c.text('draftId').isNotEmpty)
            OutlinedButton(
              onPressed: () => context.push('/payments/${c.text('draftId')}'),
              child: const Text(L.message295),
            ),
          if (['resolved', 'closed'].contains(c.status)) ...[
            const SectionTitle(L.message296),
            if (feedback != null)
              Text(L.message297(fa(feedback.number('rating')))),
            Wrap(
              spacing: 8,
              children: List.generate(
                5,
                (i) => ChoiceChip(
                  label: Text(fa(i + 1)),
                  selected: rating == i + 1,
                  onSelected: (_) => setState(() => rating = i + 1),
                ),
              ),
            ),
            TextField(
              controller: comment,
              maxLines: 2,
              decoration: const InputDecoration(labelText: L.message298),
            ),
            FilledButton(
              onPressed: () => runAction(
                context,
                () => repo.rateCase(c.id, rating, comment.text),
                success: L.message299,
              ),
              child: const Text(L.message300),
            ),
          ],
          OutlinedButton.icon(
            onPressed: () => copyId(context, c.id),
            icon: const Icon(Symbols.content_copy_rounded),
            label: const Text(L.message301),
          ),
          FilledButton.icon(
            onPressed: () => context.openAssistant(
              intent: 'track_case',
              contextId: c.id,
              contextRoute: '/inbox/${c.id}',
            ),
            icon: const Icon(Symbols.auto_awesome_rounded),
            label: const Text(L.message302),
          ),
        ],
      );
    },
  );
}
