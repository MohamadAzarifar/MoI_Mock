import '../../../core/localization/catalog.dart';
import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:go_router/go_router.dart';
import '../../../app/navigation.dart';
import '../../../core/design_system/components.dart';
import '../../../core/design_system/theme.dart';
import '../../../core/localization/formatters.dart';
import '../../../domain/rules/rules.dart';

/// Facets for `/services` catalog (journey domains + MoI categories).
/// Kept separate from Home domains so MoI categories do not appear as home shortcuts.
const serviceFacets = <String, (String, IconData)>{
  'services': (L.message153, Symbols.assignment_rounded),
  'area': (L.message155, Symbols.location_on_rounded),
  'civic': (L.message157, Symbols.groups_rounded),
  'safety': (L.message159, Symbols.shield_rounded),
  'public': (L.message161, Symbols.account_balance_rounded),
  'ngo': (L.message724, Symbols.groups_rounded),
  'passengers': (L.message725, Symbols.directions_bus_rounded),
  'adminViolations': (L.message726, Symbols.gavel_rounded),
  'elections': (L.message727, Symbols.how_to_vote_rounded),
  'councils': (L.message728, Symbols.account_balance_rounded),
  'religiousMinorities': (L.message729, Symbols.church_rounded),
  'parties': (L.message730, Symbols.flag_rounded),
  'complaints': (L.message731, Symbols.report_rounded),
  'immigration': (L.message732, Symbols.public_rounded),
  'divisions': (L.message733, Symbols.map_rounded),
  'selection': (L.message734, Symbols.badge_rounded),
  'borderPrograms': (L.message735, Symbols.travel_explore_rounded),
};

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
    if (!local) n++;
    return n;
  }

  void _openFilters(BuildContext context) {
    var draftMode = mode;
    var draftLocal = local;
    showFilterSheet(
      context: context,
      title: L.message682,
      onReset: () => setState(() {
        mode = 'all';
        local = true;
      }),
      onApply: () => setState(() {
        mode = draftMode;
        local = draftLocal;
      }),
      children: [
        StatefulBuilder(
          builder: (context, setSheet) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                L.message714,
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: Brand.spaceSm),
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
              const SizedBox(height: Brand.spaceLg),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text(L.message694),
                subtitle: const Text(L.message523),
                value: draftLocal,
                onChanged: (v) => setSheet(() => draftLocal = v),
              ),
            ],
          ),
        ),
      ],
    );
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
        if (!local) (L.message695, () => setState(() => local = true)),
      ];
      return PageFrame(
        title: L.message153,
        subtitle: L.message513,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SearchFilterBar(
                searchController: search,
                searchHint: L.message514,
                filterCount: filterCount,
                onSearchChanged: (_) => setState(() {}),
                onFilterPressed: () => _openFilters(context),
              ),
              const SizedBox(height: Brand.spaceMd),
              FacetSection(
                label: L.message713,
                values: {
                  'all': L.message215,
                  for (final e in serviceFacets.entries) e.key: e.value.$1,
                },
                selected: category,
                onSelect: (v) => setState(() => category = v),
              ),
              if (activeChips.isNotEmpty) ...[
                const SizedBox(height: Brand.spaceMd),
                ActiveFilterChips(chips: activeChips),
              ],
              const SizedBox(height: Brand.spaceMd),
              Row(
                children: [
                  Expanded(child: Text(L.message524(fa(items.length)))),
                  SortButton(
                    values: const {
                      'popular': L.message520,
                      'alpha': L.message521,
                      'new': L.message522,
                    },
                    selected: sort,
                    onSelected: (v) => setState(() => sort = v),
                  ),
                ],
              ),
            ],
          ),
          if (items.isEmpty)
            EmptyState(
              message: L.message525,
              action: L.message526,
              onAction: () => setState(() {
                search.clear();
                category = 'all';
                mode = 'all';
                sort = 'popular';
                local = true;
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
              icon:
                  serviceFacets[e.text('domain')]?.$2 ??
                  Symbols.assignment_rounded,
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
