import '../../../core/localization/catalog.dart';
import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:go_router/go_router.dart';
import '../../../app/navigation.dart';
import '../../../core/design_system/components.dart';
import '../../../domain/rules/rules.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key, this.query = ''});
  final String query;
  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  late final controller = TextEditingController(text: widget.query);
  String category = 'all';
  bool regionOnly = false;
  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => RepositoryGate(
    kind: 'search',
    builder: (repo) {
      const categories = {
        'service': L.message038,
        'center': L.message364,
        'project': L.message365,
        'guide': L.message366,
        'notice': L.message367,
        'case': L.message368,
      };
      String route(String kind, String id) => switch (kind) {
        'service' => '/services/$id',
        'center' => '/area/centers/$id',
        'project' => '/area/projects/$id',
        'guide' => '/guides/$id',
        'notice' => '/area/notices/$id',
        _ => '/inbox/$id',
      };
      final query = normalizePersian(controller.text);
      final results = [
        for (final kind in categories.keys)
          if (category == 'all' || category == kind)
            ...repo
                .all(kind)
                .where(
                  (e) =>
                      (!regionOnly ||
                          e.regionId.isEmpty ||
                          e.regionId == repo.regionId) &&
                      normalizePersian(
                        '${e.title} ${e.text('description')} ${e.text('body')} ${e.id}',
                      ).contains(query),
                ),
      ];
      return PageFrame(
        title: L.message369,
        children: [
          SearchBox(
            controller: controller,
            onChanged: (_) => setState(() {}),
            hint: L.message370,
          ),
          ChoiceStrip(
            values: {'all': L.message215, ...categories},
            selected: category,
            onSelect: (v) => setState(() => category = v),
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text(L.message371),
            value: regionOnly,
            onChanged: (v) => setState(() => regionOnly = v),
          ),
          if (query.isEmpty) ...[
            const SectionTitle(L.message372),
            Wrap(
              spacing: 8,
              children: [
                ...{
                  L.message373,
                  L.message046,
                  L.message062,
                  ...repo.settings.items('searchHistory').cast<String>(),
                }.map(
                  (q) => ActionChip(
                    label: Text(q),
                    onPressed: () => setState(() => controller.text = q),
                  ),
                ),
              ],
            ),
          ],
          if (results.isEmpty)
            EmptyState(
              message: L.message374,
              action: L.message002,
              onAction: () => context.openAssistant(),
            ),
          for (final e in results)
            InfoCard(
              key: ValueKey('search-${e.kind}-${e.id}'),
              title: e.title,
              subtitle: categories[e.kind],
              icon: Symbols.search_rounded,
              onTap: () async {
                await repo.rememberSearch(controller.text);
                if (context.mounted) context.push(route(e.kind, e.id));
              },
            ),
        ],
      );
    },
  );
}
