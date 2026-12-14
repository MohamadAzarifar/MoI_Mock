import '../../../core/localization/catalog.dart';
import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:go_router/go_router.dart';
import '../../../app/navigation.dart';
import '../../../core/design_system/components.dart';
import '../../../core/design_system/theme.dart';
import '../../../core/localization/formatters.dart';
import 'home_banner_carousel.dart';
import 'home_region_weather_chip.dart';
import 'mock_weather.dart';

const domains = <String, (String, IconData, String)>{
  'moi': (L.message736, Symbols.apartment_rounded, L.message737),
  'services': (L.message153, Symbols.assignment_rounded, L.message154),
  'area': (L.message155, Symbols.location_on_rounded, L.message156),
  'safety': (L.message159, Symbols.shield_rounded, L.message160),
  'civic': (L.message157, Symbols.groups_rounded, L.message158),
  'public': (L.message161, Symbols.account_balance_rounded, L.message162),
};

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});
  @override
  Widget build(BuildContext context) => RepositoryGate(
    kind: 'case',
    builder: (repo) {
      final regionName = repo.name('region', repo.regionId);
      final attention = repo.myCases
          .where((e) => e.status == 'actionRequired')
          .toList();
      final drafts = repo
          .all('draft')
          .where((e) => e.status == 'draft')
          .take(2)
          .toList();
      final alerts = repo.local('alert').take(1).toList();
      final banners = repo.all('banner').toList()
        ..sort((a, b) => a.number('sortOrder').compareTo(b.number('sortOrder')));
      final today = DateTime.now();
      final weather = mockWeatherFor(repo.regionId, today);
      return PageFrame(
        texture: PageTextureKind.noise,
        title: displayJalaliCalendar(today),
        subtitleWidget: Padding(
          padding: const EdgeInsets.only(top: Brand.spaceXs),
          child: Row(
            children: [
              HomeRegionWeatherChip(
                regionName: regionName,
                onPressed: () => context.push('/area/selector'),
              ),
              const SizedBox(width: Brand.spaceSm),
              Icon(weather.icon, size: 18, color: Brand.warning),
              const SizedBox(width: Brand.spaceXs),
              Flexible(
                child: Text(
                  '${fa('${weather.tempC}°')} · ${weather.label}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
        childSpacing: Brand.spaceXl,
        children: [
          if (banners.isNotEmpty) HomeBannerCarousel(banners: banners),
          if (alerts.isNotEmpty) ...[
            const SectionTitle(L.message183),
            ...alerts.map(
              (e) => AlertBanner(
                title: L.message184(e.title),
                subtitle: repo.clock.expired(e.text('validUntil'))
                    ? L.message185
                    : L.message186,
                expired: repo.clock.expired(e.text('validUntil')),
                onTap: () => context.push('/safety/alerts/${e.id}'),
              ),
            ),
          ],
          if (attention.isNotEmpty) ...[
            const SectionTitle(L.message685),
            ...attention.take(3).map(CaseCard.new),
          ],
          if (drafts.isNotEmpty) ...[
            const SectionTitle(L.message686),
            ...drafts.map(
              (d) => InfoCard(
                title: d.title.isEmpty ? L.message692 : d.title,
                subtitle: displayDate(d.text('updatedAt'), time: true),
                icon: Symbols.edit_note_rounded,
                onTap: () => context.push(
                  '/services/${d.text('serviceId')}/apply?draftId=${d.id}',
                ),
              ),
            ),
          ],
          Card(
            color: Brand.primary,
            child: Padding(
              padding: const EdgeInsets.all(Brand.spaceLg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(
                        Symbols.auto_awesome_rounded,
                        color: Color(0xFF8EE5DA),
                      ),
                      const SizedBox(width: Brand.spaceMd),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              L.message168.replaceAll('\n', ' '),
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                                height: 1.4,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              L.message169,
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: .9),
                                fontSize: 13,
                                height: 1.45,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: Brand.spaceMd),
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: FilledButton.tonal(
                      onPressed: () => context.openAssistant(),
                      child: const Text(L.message170),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SectionTitle(L.message172),
          LayoutBuilder(
            builder: (context, constraints) {
              final width = (constraints.maxWidth - Brand.spaceMd) / 2;
              final items = [
                (
                  L.message173,
                  Symbols.add_location_alt_rounded,
                  '/civic/reports/new',
                ),
                (L.message174, Symbols.manage_search_rounded, '/inbox'),
                (
                  L.message175,
                  Symbols.calendar_month_rounded,
                  '/appointments/new',
                ),
                (L.message176, Symbols.near_me_rounded, '/area/map'),
              ];
              return Wrap(
                spacing: Brand.spaceMd,
                runSpacing: Brand.spaceMd,
                children: [
                  for (final item in items)
                    SizedBox(
                      width: width,
                      child: DomainTile(
                        title: item.$1,
                        icon: item.$2,
                        onTap: () => context.openRoute(item.$3),
                      ),
                    ),
                ],
              );
            },
          ),
          const SectionTitle(L.message688),
          LayoutBuilder(
            builder: (context, constraints) {
              final narrow =
                  constraints.maxWidth < 350 ||
                  MediaQuery.textScalerOf(context).scale(1) > 1.4;
              final gap = Brand.spaceMd;
              final half = narrow
                  ? constraints.maxWidth
                  : (constraints.maxWidth - gap) / 2;
              return Wrap(
                spacing: gap,
                runSpacing: gap,
                children: [
                  for (final e in domains.entries)
                    SizedBox(
                      width:
                          e.key == 'moi' ||
                              (e.key == 'safety' && alerts.isNotEmpty)
                          ? constraints.maxWidth
                          : half,
                      child: DomainTile(
                        title: e.value.$1,
                        subtitle: e.value.$3,
                        icon: e.value.$2,
                        tall:
                            e.key == 'moi' ||
                            (e.key == 'safety' && alerts.isNotEmpty),
                        color: e.key == 'safety' ? Brand.danger : null,
                        onTap: () => e.key == 'moi'
                            ? context.push('/services/moi')
                            : context.openRoute('/${e.key}'),
                      ),
                    ),
                ],
              );
            },
          ),
          SectionTitle(
            L.message178,
            action: L.message179,
            onTap: () => context.go('/inbox'),
          ),
          if (repo.myCases.isEmpty) const EmptyState(message: L.message180),
          ...repo.myCases
              .where((e) => e.status != 'actionRequired')
              .take(3)
              .map(CaseCard.new),
          SectionTitle(
            L.message690,
            action: L.message179,
            onTap: () => context.go('/area'),
          ),
          ...repo
              .local('center')
              .take(1)
              .map(
                (e) => InfoCard(
                  title: e.title,
                  icon: Symbols.apartment_rounded,
                  onTap: () => context.push('/area/centers/${e.id}'),
                ),
              ),
          ...repo
              .local('notice')
              .take(1)
              .map(
                (e) => InfoCard(
                  title: e.title,
                  subtitle: e.text('publisher'),
                  icon: Symbols.campaign_rounded,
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
                  icon: Symbols.construction_rounded,
                  onTap: () => context.push('/area/projects/${e.id}'),
                ),
              ),
        ],
      );
    },
  );
}
