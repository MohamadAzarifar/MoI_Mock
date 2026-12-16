import '../../../core/localization/catalog.dart';
import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:go_router/go_router.dart';
import '../../../app/navigation.dart';
import '../../../core/design_system/components.dart';
import '../../../core/design_system/theme.dart';
import '../../../core/localization/formatters.dart';
import '../../home/presentation/home_banner_carousel.dart';

/// Journey domains on `/services` top level.
/// Kept separate from Home domains so catalog layout can differ.
/// Values: (title, icon, subtitle) — same copy as home `domains`.
const journeyFacets = <String, (String, IconData, String)>{
  'services': (L.message153, Symbols.assignment_rounded, L.message154),
  'area': (L.message155, Symbols.location_on_rounded, L.message156),
  'civic': (L.message157, Symbols.groups_rounded, L.message158),
  'news': (L.message159, Symbols.newspaper_rounded, L.message160),
  'public': (L.message161, Symbols.account_balance_rounded, L.message162),
};

/// MoI help-desk categories nested under `/services/moi`.
/// Home links to the MoI parent via `/services/moi`; these facets stay nested.
const moiHelpDeskFacets = <String, (String, IconData)>{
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

/// Combined lookup for category titles/icons (journey + MoI).
const serviceFacets = <String, (String, IconData)>{
  'services': (L.message153, Symbols.assignment_rounded),
  'area': (L.message155, Symbols.location_on_rounded),
  'civic': (L.message157, Symbols.groups_rounded),
  'news': (L.message159, Symbols.newspaper_rounded),
  'public': (L.message161, Symbols.account_balance_rounded),
  ...moiHelpDeskFacets,
};

/// Icons for top-level quick services on `/services` (not category hubs).
const quickServiceIcons = <String, IconData>{
  'SRV-066': Symbols.receipt_long_rounded,
  'SRV-067': Symbols.wifi_rounded,
  'SRV-068': Symbols.phone_iphone_rounded,
  'SRV-069': Symbols.travel_explore_rounded,
  'SRV-070': Symbols.campaign_rounded,
};

class ServicesScreen extends StatelessWidget {
  const ServicesScreen({super.key});
  @override
  Widget build(BuildContext context) => RepositoryGate(
    kind: 'banner',
    builder: (repo) {
      final facets = [
        const MapEntry(
          'moi',
          (L.message736, Symbols.apartment_rounded, L.message737),
        ),
        ...journeyFacets.entries,
      ];
      final quick = repo
          .all('service')
          .where((e) => e.text('domain') == 'quick' && repo.servesRegion(e))
          .toList()
        ..sort(
          (a, b) => b.number('popularity').compareTo(a.number('popularity')),
        );
      final banners = repo.all('banner').toList()
        ..sort(
          (a, b) => a.number('sortOrder').compareTo(b.number('sortOrder')),
        );
      return PageFrame(
        scrollKey: 'services',
        texture: PageTextureKind.noise,
        children: [
          if (banners.isNotEmpty) HomeBannerCarousel(banners: banners),
          LayoutBuilder(
            builder: (context, constraints) {
              const gap = Brand.spaceMd;
              final half = (constraints.maxWidth - gap) / 2;
              return Wrap(
                spacing: gap,
                runSpacing: gap,
                children: [
                  for (var i = 0; i < facets.length; i++)
                    SizedBox(
                      width: i % 5 == 0 ? constraints.maxWidth : half,
                      child: DomainTile(
                        key: ValueKey(facets[i].key),
                        title: facets[i].value.$1,
                        icon: facets[i].value.$2,
                        tall: i % 5 == 0,
                        onTap: () => context.push(
                          facets[i].key == 'moi'
                              ? '/services/moi'
                              : facets[i].key == 'news'
                                  ? '/news'
                                  : '/services/category/${facets[i].key}',
                        ),
                      ),
                    ),
                  for (final service in quick)
                    SizedBox(
                      width: half,
                      child: DomainTile(
                        key: ValueKey(service.id),
                        title: service.title,
                        icon:
                            quickServiceIcons[service.id] ??
                            Symbols.assignment_rounded,
                        onTap: () => context.push('/services/${service.id}'),
                      ),
                    ),
                ],
              );
            },
          ),
        ],
      );
    },
  );
}

class MoiHelpDeskScreen extends StatelessWidget {
  const MoiHelpDeskScreen({super.key});
  @override
  Widget build(BuildContext context) => RepositoryGate(
    kind: 'service',
    builder: (repo) {
      final local = repo.all('service').where(repo.servesRegion).toList();
      final facets = moiHelpDeskFacets.entries.toList();
      return PageFrame(
        title: L.message736,
        children: [
          for (final e in facets)
            ServiceTile(
              key: ValueKey(e.key),
              title: e.value.$1,
              subtitle: L.message524(
                fa(local.where((s) => s.text('domain') == e.key).length),
              ),
              icon: e.value.$2,
              onTap: () => context.push('/services/category/${e.key}'),
            ),
        ],
      );
    },
  );
}

class ServiceCategoryScreen extends StatefulWidget {
  const ServiceCategoryScreen(this.domain, {super.key});
  final String domain;
  @override
  State<ServiceCategoryScreen> createState() => _ServiceCategoryScreenState();
}

class _ServiceCategoryScreenState extends State<ServiceCategoryScreen> {
  String sort = 'popular';

  @override
  Widget build(BuildContext context) {
    final facet = serviceFacets[widget.domain];
    final title = facet?.$1 ?? widget.domain;
    final icon = facet?.$2 ?? Symbols.assignment_rounded;
    return RepositoryGate(
      kind: 'service',
      builder: (repo) {
        final items = repo
            .all('service')
            .where(
              (e) =>
                  e.text('domain') == widget.domain && repo.servesRegion(e),
            )
            .toList();
        items.sort(
          (a, b) => sort == 'alpha'
              ? a.title.compareTo(b.title)
              : sort == 'new'
              ? b.id.compareTo(a.id)
              : b.number('popularity').compareTo(a.number('popularity')),
        );
        return PageFrame(
          title: title,
          children: [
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
            if (items.isEmpty)
              EmptyState(
                message: L.message525,
                action: L.message526,
                onAction: () => setState(() => sort = 'popular'),
              ),
            for (final e in items)
              ServiceTile(
                key: ValueKey(e.id),
                title: e.title,
                subtitle: L.message527(
                  repo.name('authority', e.text('authorityId')),
                  e.text('duration'),
                ),
                icon: icon,
                onTap: () => context.push('/services/${e.id}'),
              ),
          ],
        );
      },
    );
  }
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
