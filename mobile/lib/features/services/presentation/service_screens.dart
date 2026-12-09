import '../../../core/localization/catalog.dart';
import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:go_router/go_router.dart';
import '../../../app/navigation.dart';
import '../../../core/design_system/components.dart';
import '../../../core/localization/formatters.dart';
import '../../../domain/rules/rules.dart';
import '../../home/presentation/home_screen.dart';

class ServicesScreen extends StatefulWidget {
  const ServicesScreen({
    super.key,
    this.initialQuery = '',
    this.initialCategory = 'all',
  });
  final String initialQuery, initialCategory;
  @override
  State<ServicesScreen> createState() => _ServicesScreenState();
}

class _ServicesScreenState extends State<ServicesScreen> {
  late final TextEditingController search = TextEditingController(
    text: widget.initialQuery,
  );
  late String category = widget.initialCategory;
  String mode = 'all', sort = 'popular';
  bool local = true;
  @override
  void dispose() {
    search.dispose();
    super.dispose();
  }

  int get filterCount {
    var n = 0;
    if (mode != 'all') n++;
    if (sort != 'popular') n++;
    if (!local) n++;
    return n;
  }

  @override
  Widget build(BuildContext context) => RepositoryGate(
    kind: 'service',
    builder: (repo) {
      final query = normalizePersian(search.text);
      final items = repo
          .all('service')
          .where(
            (e) =>
                (category == 'all' || e.text('domain') == category) &&
                (mode == 'all' || e.text('deliveryMode') == mode) &&
                (!local || e.items('regionIds').contains(repo.regionId)) &&
                normalizePersian(
                  '${e.title} ${e.text('description')} ${e.id}',
                ).contains(query),
          )
          .toList();
      items.sort(
        (a, b) => sort == 'alpha'
            ? a.title.compareTo(b.title)
            : sort == 'new'
            ? b.id.compareTo(a.id)
            : b.number('popularity').compareTo(a.number('popularity')),
      );
      final activeChips = <(String, VoidCallback)>[
        if (mode != 'all')
          (
            {
              'native': L.message516,
              'integrated': L.message517,
              'federated': L.message518,
            }[mode]!,
            () => setState(() => mode = 'all'),
          ),
        if (sort != 'popular')
          (
            {
              'alpha': L.message521,
              'new': L.message522,
            }[sort]!,
            () => setState(() => sort = 'popular'),
          ),
        if (!local)
          (L.message695, () => setState(() => local = true)),
      ];
      return PageFrame(
        title: L.message153,
        subtitle: L.message513,
        children: [
          SearchBox(
            controller: search,
            onChanged: (_) => setState(() {}),
            hint: L.message514,
          ),
          ChoiceStrip(
            values: {
              'all': L.message215,
              for (final e in domains.entries.where(
                (e) => e.key != 'assistant',
              ))
                e.key: e.value.$1,
            },
            selected: category,
            onSelect: (v) => setState(() => category = v),
          ),
          Row(
            children: [
              FilterButton(
                activeCount: filterCount,
                onPressed: () {
                  var draftMode = mode;
                  var draftSort = sort;
                  var draftLocal = local;
                  showFilterSheet(
                    context: context,
                    title: L.message682,
                    onReset: () => setState(() {
                      mode = 'all';
                      sort = 'popular';
                      local = true;
                    }),
                    onApply: () => setState(() {
                      mode = draftMode;
                      sort = draftSort;
                      local = draftLocal;
                    }),
                    children: [
                      Text(
                        L.message695,
                        style: Theme.of(context).textTheme.titleSmall,
                      ),
                      StatefulBuilder(
                        builder: (context, setSheet) => Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            ChoiceStrip(
                              values: const {
                                'all': L.message515,
                                'native': L.message516,
                                'integrated': L.message517,
                                'federated': L.message518,
                              },
                              selected: draftMode,
                              onSelect: (v) => setSheet(() => draftMode = v),
                            ),
                            const SizedBox(height: 16),
                            DropdownButtonFormField<String>(
                              initialValue: draftSort,
                              decoration: const InputDecoration(
                                labelText: L.message519,
                              ),
                              items: const [
                                DropdownMenuItem(
                                  value: 'popular',
                                  child: Text(L.message520),
                                ),
                                DropdownMenuItem(
                                  value: 'alpha',
                                  child: Text(L.message521),
                                ),
                                DropdownMenuItem(
                                  value: 'new',
                                  child: Text(L.message522),
                                ),
                              ],
                              onChanged: (v) =>
                                  setSheet(() => draftSort = v!),
                            ),
                            SwitchListTile(
                              contentPadding: EdgeInsets.zero,
                              title: const Text(L.message523),
                              value: draftLocal,
                              onChanged: (v) =>
                                  setSheet(() => draftLocal = v),
                            ),
                          ],
                        ),
                      ),
                    ],
                  );
                },
              ),
            ],
          ),
          ActiveFilterChips(chips: activeChips),
          Text(L.message524(fa(items.length))),
          if (items.isEmpty)
            EmptyState(
              message: L.message525,
              action: L.message526,
              onAction: () => setState(() {
                search.clear();
                category = 'all';
                mode = 'all';
              }),
            ),
          for (final e in items)
            ServiceTile(
              key: ValueKey(e.id),
              title: e.title,
              subtitle: L.message527(
                repo.name('authority', e.text('authorityId')),
                e.text('duration'),
              ),
              icon: domains[e.text('domain')]?.$2 ?? Symbols.assignment_rounded,
              onTap: () => context.push('/services/${e.id}'),
            ),
        ],
      );
    },
  );
}

class ServiceDetailScreen extends StatelessWidget {
  const ServiceDetailScreen(this.id, {super.key});
  final String id;
  @override
  Widget build(BuildContext context) => RepositoryGate(
    kind: 'service',
    builder: (repo) {
      final e = repo.get('service', id);
      if (e == null) {
        return const PageFrame(title: L.message528, children: [EmptyState()]);
      }
      final target = e.text('target') == 'apply'
          ? '/services/$id/apply'
          : e.text('target');
      return PageFrame(
        title: e.title,
        subtitle: fa(e.id),
        children: [
          InfoCard(
            title: repo.name('authority', e.text('authorityId')),
            subtitle: e.text('description'),
            icon: Symbols.assignment_rounded,
          ),
          if (e.text('deliveryMode') != 'native')
            const DemoLabel(text: L.message529),
          if (e.number('fee') > 0) const DemoLabel(text: L.message530),
          KeyValue(L.message531, e.text('audience')),
          KeyValue(L.message532, e.text('duration')),
          KeyValue(
            L.message533,
            e.number('fee') == 0
                ? L.message534
                : L.message190(fa(e.number('fee'))),
          ),
          const SectionTitle(L.message535),
          for (final requirement in [
            ...e.items('requirements'),
            ...e.items('documents'),
          ])
            Text('• $requirement'),
          const InfoCard(
            title: L.message536,
            subtitle: L.message537,
            icon: Symbols.route_rounded,
          ),
          ExpansionTile(
            key: PageStorageKey('service-faq-$id'),
            title: const Text(L.message538),
            children: const [
              Padding(padding: EdgeInsets.all(16), child: Text(L.message539)),
            ],
          ),
          FilledButton(
            key: const Key('start-service'),
            onPressed: () => context.push(target),
            child: Text(
              e.text('target') == 'apply' ? L.message540 : L.message541,
            ),
          ),
          OutlinedButton.icon(
            onPressed: () => context.openAssistant(
              intent: 'fill_form',
              contextId: id,
              contextRoute: '/services/$id',
            ),
            icon: const Icon(Symbols.auto_awesome_rounded),
            label: const Text(L.message542),
          ),
        ],
      );
    },
  );
}
