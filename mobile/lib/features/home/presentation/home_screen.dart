import '../../../core/localization/catalog.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../app/navigation.dart';
import '../../../core/design_system/components.dart';
import '../../../core/design_system/theme.dart';
import '../../../core/localization/formatters.dart';

const domains = <String, (String, IconData, String)>{
  'services': (L.message153, Icons.assignment_outlined, L.message154),
  'area': (L.message155, Icons.location_on_outlined, L.message156),
  'civic': (L.message157, Icons.groups_outlined, L.message158),
  'safety': (L.message159, Icons.shield_outlined, L.message160),
  'public': (L.message161, Icons.account_balance_outlined, L.message162),
  'assistant': (L.message163, Icons.auto_awesome_outlined, L.message164),
};

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});
  @override
  Widget build(BuildContext context) => RepositoryGate(
    kind: 'case',
    builder: (repo) => PageFrame(
      title: L.message165(repo.profile?.text('firstName') ?? ''),
      subtitle: L.message166(displayDate(repo.clock.iso)),
      children: [
        InfoCard(
          title: repo.name('region', repo.regionId),
          subtitle: L.message167,
          icon: Icons.location_on_outlined,
          color: Brand.teal,
          onTap: () => context.push('/area/selector'),
        ),
        Container(
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Brand.primary, Color(0xFF245C83)],
            ),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(
                Icons.auto_awesome,
                color: Color(0xFF8EE5DA),
                size: 30,
              ),
              const SizedBox(height: 12),
              const Text(
                L.message168,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 23,
                  fontWeight: FontWeight.bold,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                L.message169,
                style: TextStyle(color: Colors.white, height: 1.6),
              ),
              const SizedBox(height: 16),
              FilledButton.tonal(
                onPressed: () => context.go('/assistant'),
                child: const Text(L.message170),
              ),
            ],
          ),
        ),
        OutlinedButton.icon(
          onPressed: () => context.push('/search'),
          icon: const Icon(Icons.search),
          label: const Text(L.message171),
        ),
        const SectionTitle(L.message172),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final item in [
              (
                L.message173,
                Icons.add_location_alt_outlined,
                '/civic/reports/new',
              ),
              (L.message174, Icons.manage_search, '/inbox'),
              (
                L.message175,
                Icons.calendar_month_outlined,
                '/appointments/new',
              ),
              (L.message176, Icons.near_me_outlined, '/area/map'),
            ])
              OutlinedButton.icon(
                onPressed: () => context.openRoute(item.$3),
                icon: Icon(item.$2, size: 20),
                label: Text(item.$1),
              ),
          ],
        ),
        const SectionTitle(L.message177),
        LayoutBuilder(
          builder: (context, constraints) {
            final columns =
                constraints.maxWidth < 350 ||
                    MediaQuery.textScalerOf(context).scale(1) > 1.4
                ? 1
                : 2;
            final width = (constraints.maxWidth - (columns - 1) * 12) / columns;
            return Wrap(
              spacing: 12,
              runSpacing: 12,
              children: domains.entries
                  .map(
                    (e) => SizedBox(
                      width: width,
                      child: InfoCard(
                        title: e.value.$1,
                        subtitle: e.value.$3,
                        icon: e.value.$2,
                        onTap: () => context.openRoute('/${e.key}'),
                      ),
                    ),
                  )
                  .toList(),
            );
          },
        ),
        SectionTitle(
          L.message178,
          action: L.message179,
          onTap: () => context.go('/inbox'),
        ),
        if (repo.myCases.isEmpty) const EmptyState(message: L.message180),
        ...repo.myCases.take(3).map((e) => CaseCard(e)),
        SectionTitle(
          L.message181,
          action: L.message179,
          onTap: () => context.go('/area'),
        ),
        ...repo
            .local('notice')
            .take(1)
            .map(
              (e) => InfoCard(
                title: e.title,
                subtitle: e.text('publisher'),
                icon: Icons.campaign_outlined,
                onTap: () => context.push('/area/notices/${e.id}'),
              ),
            ),
        ...repo
            .local('project')
            .take(1)
            .map(
              (e) => InfoCard(
                title: e.title,
                subtitle: L.message182(fa(e.number('progress'))),
                icon: Icons.construction_outlined,
                onTap: () => context.push('/area/projects/${e.id}'),
              ),
            ),
        ...repo
            .local('center')
            .take(1)
            .map(
              (e) => InfoCard(
                title: e.title,
                icon: Icons.apartment,
                onTap: () => context.push('/area/centers/${e.id}'),
              ),
            ),
        const SectionTitle(L.message183),
        ...repo
            .local('alert')
            .take(1)
            .map(
              (e) => InfoCard(
                title: L.message184(e.title),
                subtitle: repo.clock.expired(e.text('validUntil'))
                    ? L.message185
                    : L.message186,
                icon: Icons.shield_outlined,
                onTap: () => context.push('/safety/alerts/${e.id}'),
              ),
            ),
      ],
    ),
  );
}
