import '../../../core/localization/catalog.dart';
import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:go_router/go_router.dart';
import '../../../app/navigation.dart';
import '../../../core/design_system/components.dart';
import '../../../core/design_system/theme.dart';
import '../../../core/localization/formatters.dart';
import '../../home/presentation/home_banner_carousel.dart';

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

String _hubRoute(String key) => switch (key) {
  'moi' => '/services/moi',
  'news' => '/news',
  _ => '/services/category/$key',
};

class ServicesScreen extends StatelessWidget {
  const ServicesScreen({super.key});
  @override
  Widget build(BuildContext context) => RepositoryGate(
    kind: 'banner',
    builder: (repo) {
      final banners = [
        for (final banner
            in (repo.all('banner').toList()..sort(
              (a, b) =>
                  a.number('sortOrder').compareTo(b.number('sortOrder')),
            )))
          banner.id == 'BANNER-001'
              ? banner.copy({
                  'title': 'صدور مجوز پروانه تأسیس سمن ملی',
                  'subtitle':
                      'ثبت درخواست و پیگیری صدور پروانه تأسیس سازمان مردم‌نهاد',
                  'destination': '/services/SRV-002',
                  'details': [
                    'هویت سمن',
                    'موضوع فعالیت',
                    'پیگیری آنلاین',
                  ],
                })
              : banner,
      ];
      final electionAds = repo.get('service', 'SRV-070');
      final finance = [
        for (final id in const ['SRV-066', 'SRV-067', 'SRV-068', 'SRV-069'])
          if (repo.get('service', id) case final service?
              when repo.servesRegion(service))
            service,
      ];
      const countryHubs = <(String, String, IconData, bool)>[
        ('moi', L.message736, Symbols.apartment_rounded, true),
        ('civic', L.message157, Symbols.groups_rounded, false),
        ('public', L.message161, Symbols.account_balance_rounded, false),
      ];
      const publicHubs = <(String, String, IconData)>[
        ('services', L.message153, Symbols.assignment_rounded),
        ('area', L.message155, Symbols.location_on_rounded),
        ('news', L.message159, Symbols.newspaper_rounded),
      ];
      return PageFrame(
        scrollKey: 'services',
        texture: PageTextureKind.noise,
        children: [
          if (banners.isNotEmpty) HomeBannerCarousel(banners: banners),
          const SectionTitle(L.message824),
          LayoutBuilder(
            builder: (context, constraints) {
              const gap = Brand.spaceMd;
              final half = (constraints.maxWidth - gap) / 2;
              return Wrap(
                spacing: gap,
                runSpacing: gap,
                children: [
                  for (final hub in countryHubs)
                    SizedBox(
                      width: hub.$4 ? constraints.maxWidth : half,
                      child: DomainTile(
                        key: ValueKey(hub.$1),
                        title: hub.$2,
                        icon: hub.$3,
                        tall: hub.$4,
                        onTap: () => context.push(_hubRoute(hub.$1)),
                      ),
                    ),
                  if (electionAds != null && repo.servesRegion(electionAds))
                    SizedBox(
                      width: half,
                      child: DomainTile(
                        key: ValueKey(electionAds.id),
                        title: electionAds.title,
                        icon:
                            quickServiceIcons[electionAds.id] ??
                            Symbols.assignment_rounded,
                        onTap: () =>
                            context.push('/services/${electionAds.id}'),
                      ),
                    ),
                ],
              );
            },
          ),
          const SectionTitle(L.message825),
          LayoutBuilder(
            builder: (context, constraints) {
              const gap = Brand.spaceMd;
              final half = (constraints.maxWidth - gap) / 2;
              return Wrap(
                spacing: gap,
                runSpacing: gap,
                children: [
                  for (final hub in publicHubs)
                    SizedBox(
                      width: half,
                      child: DomainTile(
                        key: ValueKey(hub.$1),
                        title: hub.$2,
                        icon: hub.$3,
                        onTap: () => context.push(_hubRoute(hub.$1)),
                      ),
                    ),
                ],
              );
            },
          ),
          const SectionTitle(L.message823),
          LayoutBuilder(
            builder: (context, constraints) {
              const gap = Brand.spaceMd;
              final half = (constraints.maxWidth - gap) / 2;
              return Wrap(
                spacing: gap,
                runSpacing: gap,
                children: [
                  for (final service in finance)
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
