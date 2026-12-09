import '../../../core/localization/catalog.dart';
import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:go_router/go_router.dart';
import '../../../core/design_system/components.dart';
import '../../../core/localization/formatters.dart';
import '../../../domain/rules/rules.dart';

class PublicScreen extends StatelessWidget {
  const PublicScreen({super.key});
  @override
  Widget build(BuildContext context) => PageFrame(
    title: L.message161,
    subtitle: L.message375,
    children: [
      const DemoLabel(text: L.message376),
      for (final item in [
        ('elections', L.message377, Symbols.how_to_vote_rounded),
        ('organizations', L.message378, Symbols.groups_rounded),
        ('immigration', L.message379, Symbols.language_rounded),
        ('divisions', L.message380, Symbols.account_tree_rounded),
      ])
        InfoCard(
          title: item.$2,
          icon: item.$3,
          onTap: () => context.push('/public/${item.$1}'),
        ),
    ],
  );
}

class GuideScreen extends StatelessWidget {
  const GuideScreen({super.key, this.topic = '', this.id = ''});
  final String topic, id;
  @override
  Widget build(BuildContext context) => RepositoryGate(
    kind: 'guide',
    builder: (repo) {
      final guide = id.isNotEmpty
          ? repo.get('guide', id)
          : repo
                .all('guide')
                .where((e) => e.text('topic') == topic)
                .firstOrNull;
      return PageFrame(
        title: guide?.title ?? L.message381,
        children: [
          if (guide == null)
            const EmptyState()
          else ...[
            DemoLabel(
              danger: guide.text('topic') == 'safety',
              text: guide.text('topic') == 'elections'
                  ? L.message382
                  : L.message383,
            ),
            Text(
              guide.text('body'),
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            const SectionTitle(L.message384),
            InfoCard(
              title: guide.text('source'),
              subtitle: L.message385(
                guide.text('publisher'),
                displayDate(guide.text('updatedAt')),
                displayDate(guide.text('validUntil')),
              ),
              icon: Symbols.source_rounded,
            ),
            if (guide.text('topic') == 'organizations') ...[
              const InfoCard(title: L.message386, subtitle: L.message387),
              OutlinedButton(
                onPressed: () => context.push(
                  '/services/SRV-002/apply?title=${Uri.encodeComponent(L.message388)}',
                ),
                child: const Text(L.message389),
              ),
            ],
            if (guide.text('topic') == 'safety')
              OutlinedButton(
                onPressed: () => context.push('/area/map?filter=shelters'),
                child: const Text(L.message390),
              ),
            TextButton(
              onPressed: () => context.push('/help'),
              child: const Text(L.message391),
            ),
          ],
        ],
      );
    },
  );
}

class DivisionsScreen extends StatefulWidget {
  const DivisionsScreen({super.key});
  @override
  State<DivisionsScreen> createState() => _DivisionsScreenState();
}

class _DivisionsScreenState extends State<DivisionsScreen> {
  String query = '';
  String? selected;
  @override
  Widget build(BuildContext context) => RepositoryGate(
    kind: 'region',
    builder: (repo) {
      final selectedRegion = selected == null
          ? null
          : repo.get('region', selected!);
      final rows = repo
          .all('region')
          .where(
            (e) => query.isNotEmpty
                ? normalizePersian(e.title).contains(normalizePersian(query))
                : e.text('parentId') == (selected ?? ''),
          );
      const levels = {
        'country': L.message392,
        'province': L.message393,
        'county': L.message394,
        'city': L.message395,
        'urbanDistrict': L.message396,
      };
      return PageFrame(
        title: L.message397,
        children: [
          const DemoLabel(text: L.message398),
          SearchBox(
            onChanged: (v) => setState(() => query = v),
            hint: L.message399,
          ),
          if (selectedRegion != null) ...[
            KeyValue(L.message400, levels[selectedRegion.text('level')] ?? ''),
            Text(selectedRegion.title),
            TextButton(
              onPressed: () => setState(
                () => selected = selectedRegion.text('parentId').isEmpty
                    ? null
                    : selectedRegion.text('parentId'),
              ),
              child: const Text(L.message401),
            ),
          ],
          for (final e in rows)
            InfoCard(
              title: e.title,
              subtitle: levels[e.text('level')],
              icon: Symbols.account_tree_rounded,
              onTap: () => setState(() {
                selected = e.id;
                query = '';
              }),
            ),
          if (rows.isEmpty && selectedRegion?.text('level') == 'urbanDistrict')
            FilledButton(
              onPressed: () async {
                await repo.selectRegion(selectedRegion!.id);
                if (context.mounted) context.go('/area');
              },
              child: const Text(L.message402),
            ),
        ],
      );
    },
  );
}
