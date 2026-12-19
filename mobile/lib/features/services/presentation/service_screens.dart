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
              (a, b) => a.number('sortOrder').compareTo(b.number('sortOrder')),
            )))
          banner.id == 'BANNER-001'
              ? banner.copy({
                  'title': 'صدور مجوز پروانه تأسیس سمن ملی',
                  'subtitle':
                      'ثبت درخواست و پیگیری صدور پروانه تأسیس سازمان مردم‌نهاد',
                  'destination': '/services/SRV-002',
                  'details': ['هویت سمن', 'موضوع فعالیت', 'پیگیری آنلاین'],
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
              (e) => e.text('domain') == widget.domain && repo.servesRegion(e),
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
      final rawTarget = e.text('target');
      final target = rawTarget == 'apply' ? '/services/$id/apply' : rawTarget;
      final isApply = rawTarget == 'apply';
      final fee = e.number('fee');
      final documents = [
        for (final item in e.items('documents'))
          if ('$item' != 'بدون پیوست در نسخه') '$item',
      ];
      final description = e.text('description');
      final showDescription = !_isBoilerplateDescription(e.title, description);
      final remoteDelivery =
          e.text('deliveryMode') == 'integrated' ||
          e.text('deliveryMode') == 'federated';
      return PageFrame(
        title: e.title,
        subtitle: fa(e.id),
        childSpacing: Brand.spaceXl,
        children: [
          if (showDescription)
            Text(
              description,
              style: Theme.of(
                context,
              ).textTheme.bodyLarge?.copyWith(height: 1.5),
            ),
          Wrap(
            spacing: Brand.spaceSm,
            runSpacing: Brand.spaceSm,
            children: [
              _ServiceMetaChip(
                icon: Symbols.apartment_rounded,
                label: repo.name('authority', e.text('authorityId')),
              ),
              _ServiceMetaChip(
                icon: Symbols.schedule_rounded,
                label: _durationValue(e.text('duration')),
              ),
              _ServiceMetaChip(
                icon: Symbols.payments_rounded,
                label: fee == 0 ? L.message534 : L.message190(faAmount(fee)),
              ),
              _ServiceMetaChip(
                icon: Symbols.person_rounded,
                label: e.text('audience'),
              ),
              if (fee > 0)
                const _ServiceMetaChip(
                  icon: Symbols.science_rounded,
                  label: L.message831,
                ),
            ],
          ),
          if (remoteDelivery) const DemoLabel(text: L.message834),
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              FilledButton(
                key: const Key('start-service'),
                onPressed: () => context.push(target),
                child: Text(_serviceCta(rawTarget)),
              ),
              if (isApply) ...[
                const SizedBox(height: Brand.spaceMd),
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
            ],
          ),
          _ServiceSection(
            title: L.message828,
            children: [
              for (final requirement in e.items('requirements'))
                _ServiceCheckItem('$requirement'),
            ],
          ),
          if (documents.isNotEmpty)
            _ServiceSection(
              title: L.message829,
              children: [
                for (final document in documents) _ServiceCheckItem(document),
              ],
            ),
          _ServiceSection(
            title: L.message536,
            children: [_ServicePath(steps: _serviceSteps(rawTarget))],
          ),
          Card(
            child: ExpansionTile(
              key: PageStorageKey('service-faq-$id'),
              title: const Text(L.message538),
              children: const [
                Padding(
                  padding: EdgeInsets.fromLTRB(16, 0, 16, 16),
                  child: Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: Text(L.message539),
                  ),
                ),
              ],
            ),
          ),
        ],
      );
    },
  );
}

String _durationValue(String raw) =>
    raw.replaceFirst(RegExp(r'^زمان تقریبی:\s*'), '');

bool _isBoilerplateDescription(String title, String description) {
  final cleaned = description
      .replaceAll('؛ مسیر قابل پیگیری .', '')
      .replaceAll('؛ مسیر قابل پیگیری.', '')
      .trim();
  return cleaned.isEmpty || cleaned == title;
}

String _serviceCta(String target) {
  if (target == 'apply') return L.message540;
  if (target.startsWith('/appointments')) return L.message108;
  if (target == '/news' || target.startsWith('/public/')) return L.message839;
  if (target.startsWith('/area/map')) return L.message840;
  if (target == '/inbox') return L.message841;
  if (target.contains('/new')) return L.message540;
  return L.message842;
}

List<String> _serviceSteps(String target) {
  if (target.startsWith('/appointments')) {
    return const [L.message846, L.message847, L.message848, L.message849];
  }
  if (target == '/news' ||
      target.startsWith('/public/') ||
      target.startsWith('/area/map') ||
      target == '/inbox' ||
      target.startsWith('/area')) {
    return const [L.message850, L.message851];
  }
  return const [L.message843, L.message283, L.message844, L.message845];
}

class _ServiceSection extends StatelessWidget {
  const _ServiceSection({required this.title, required this.children});
  final String title;
  final List<Widget> children;
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      SectionTitle(title),
      const SizedBox(height: Brand.spaceMd),
      for (final (index, child) in children.indexed) ...[
        child,
        if (index < children.length - 1) const SizedBox(height: Brand.spaceSm),
      ],
    ],
  );
}

class _ServiceMetaChip extends StatelessWidget {
  const _ServiceMetaChip({required this.icon, required this.label});
  final IconData icon;
  final String label;
  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsetsDirectional.fromSTEB(10, 8, 12, 8),
      decoration: BoxDecoration(
        color: scheme.surface,
        borderRadius: BorderRadius.circular(Brand.radiusMd),
        border: Border.all(color: scheme.outlineVariant.withValues(alpha: .6)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 18, color: scheme.primary),
          const SizedBox(width: 6),
          Text(
            label,
            style: Theme.of(
              context,
            ).textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}

class _ServicePath extends StatelessWidget {
  const _ServicePath({required this.steps});
  final List<String> steps;
  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (final (index, step) in steps.indexed)
          _ServicePathStep(
            index: index + 1,
            label: step,
            isLast: index == steps.length - 1,
          ),
      ],
    );
  }
}

class _ServicePathStep extends StatelessWidget {
  const _ServicePathStep({
    required this.index,
    required this.label,
    required this.isLast,
  });
  final int index;
  final String label;
  final bool isLast;
  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 28,
          child: Column(
            children: [
              CircleAvatar(
                radius: 14,
                backgroundColor: scheme.primary.withValues(alpha: .12),
                foregroundColor: scheme.primary,
                child: Text(
                  fa(index),
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              if (!isLast)
                Container(
                  width: 2,
                  height: 18,
                  margin: const EdgeInsets.symmetric(vertical: 4),
                  color: scheme.primary.withValues(alpha: .28),
                ),
            ],
          ),
        ),
        const SizedBox(width: Brand.spaceMd),
        Expanded(
          child: Padding(
            padding: EdgeInsets.only(top: 4, bottom: isLast ? 0 : 10),
            child: Text(
              label,
              style: Theme.of(
                context,
              ).textTheme.bodyLarge?.copyWith(height: 1.4),
            ),
          ),
        ),
      ],
    );
  }
}

class _ServiceCheckItem extends StatelessWidget {
  const _ServiceCheckItem(this.text);
  final String text;
  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Icon(
        Symbols.check_circle_rounded,
        size: 20,
        color: Theme.of(context).colorScheme.primary,
      ),
      const SizedBox(width: Brand.spaceSm),
      Expanded(
        child: Text(
          text,
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(height: 1.5),
        ),
      ),
    ],
  );
}
