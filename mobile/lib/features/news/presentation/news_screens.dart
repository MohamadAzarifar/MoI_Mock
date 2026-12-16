import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../../../core/design_system/components.dart';
import '../../../core/design_system/theme.dart';
import '../../../core/localization/catalog.dart';
import '../../../core/localization/formatters.dart';
import '../../../domain/entities/entity.dart';

/// Gradient pairs for news cards (same family as home banner carousel).
const newsTones = <(Color, Color)>[
  (Color(0xFF5B21B6), Color(0xFF2E1065)),
  (Color(0xFF9F1239), Color(0xFF4C0519)),
  (Color(0xFF166534), Color(0xFF14532D)),
  (Color(0xFF1D4ED8), Color(0xFF1E3A8A)),
  (Color(0xFF86198F), Color(0xFF701A75)),
  (Color(0xFF9A3412), Color(0xFF7C2D12)),
];

(Color, Color) newsToneFor(Entity e) =>
    newsTones[e.number('toneIndex') % newsTones.length];

IconData newsIconFor(Entity e) {
  switch (e.text('category')) {
    case 'weather':
      return Symbols.ac_unit_rounded;
    case 'energy':
      return Symbols.energy_savings_leaf_rounded;
    case 'admin':
      return Symbols.apartment_rounded;
    case 'readiness':
      return Symbols.shield_rounded;
    default:
      return Symbols.newspaper_rounded;
  }
}

List<Entity> sortedNews(Iterable<Entity> items) {
  final list = items.toList()
    ..sort((a, b) {
      final featured = (b.flag('featured') ? 1 : 0) - (a.flag('featured') ? 1 : 0);
      if (featured != 0) return featured;
      return b.text('publishedAt').compareTo(a.text('publishedAt'));
    });
  return list;
}

class NewsListScreen extends StatelessWidget {
  const NewsListScreen({super.key});

  @override
  Widget build(BuildContext context) => RepositoryGate(
    kind: 'news',
    builder: (repo) {
      final items = sortedNews(repo.all('news'));
      if (items.isEmpty) {
        return const PageFrame(
          title: L.message819,
          children: [EmptyState()],
        );
      }
      final featured = items.first;
      final rest = items.skip(1).toList();
      final pair = rest.take(2).toList();
      final compact = rest.skip(2).toList();
      return PageFrame(
        title: L.message819,
        subtitle: L.message820,
        children: [
          NewsFeaturedCard(
            item: featured,
            onTap: () => context.push('/news/${featured.id}'),
          ),
          if (pair.isNotEmpty)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (var i = 0; i < pair.length; i++) ...[
                  if (i > 0) const SizedBox(width: Brand.spaceMd),
                  Expanded(
                    child: NewsHalfCard(
                      item: pair[i],
                      onTap: () => context.push('/news/${pair[i].id}'),
                    ),
                  ),
                ],
                if (pair.length == 1) const Spacer(),
              ],
            ),
          for (final item in compact)
            NewsCompactCard(
              item: item,
              onTap: () => context.push('/news/${item.id}'),
            ),
        ],
      );
    },
  );
}

class NewsDetailScreen extends StatelessWidget {
  const NewsDetailScreen(this.id, {super.key});
  final String id;

  @override
  Widget build(BuildContext context) => RepositoryGate(
    kind: 'news',
    builder: (repo) {
      final n = repo.get('news', id);
      return PageFrame(
        title: n?.title ?? L.message819,
        children: [
          if (n == null)
            const EmptyState(message: L.message821)
          else ...[
            NewsFeaturedCard(item: n, onTap: null, compactHero: true),
            Text(
              n.title,
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            Text(n.text('body')),
            KeyValue(L.message344, n.text('publisher')),
            KeyValue(L.message345, displayDate(n.text('publishedAt'), time: true)),
            KeyValue(L.message822, n.text('source')),
            if (n.regionId.isNotEmpty)
              KeyValue(L.message346, repo.name('region', n.regionId)),
          ],
        ],
      );
    },
  );
}

class NewsFeaturedCard extends StatelessWidget {
  const NewsFeaturedCard({
    super.key,
    required this.item,
    required this.onTap,
    this.compactHero = false,
  });
  final Entity item;
  final VoidCallback? onTap;
  final bool compactHero;

  @override
  Widget build(BuildContext context) {
    final tone = newsToneFor(item);
    final height = compactHero ? 120.0 : 180.0;
    final card = Material(
      color: Theme.of(context).colorScheme.surface,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Brand.radiusXl),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            height: height,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [tone.$1, tone.$2],
              ),
            ),
            child: Stack(
              children: [
                PositionedDirectional(
                  end: -20,
                  bottom: -24,
                  child: Icon(
                    newsIconFor(item),
                    size: 140,
                    color: Colors.white.withValues(alpha: .12),
                  ),
                ),
                PositionedDirectional(
                  start: Brand.spaceLg,
                  bottom: Brand.spaceLg,
                  child: Icon(
                    newsIconFor(item),
                    size: 36,
                    color: Colors.white.withValues(alpha: .95),
                  ),
                ),
              ],
            ),
          ),
          if (!compactHero)
            Padding(
              padding: const EdgeInsets.all(Brand.spaceLg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.text('publisher'),
                    style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: Brand.spaceXs),
                  Text(
                    item.title,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                      height: 1.35,
                    ),
                  ),
                  if (item.text('summary').isNotEmpty) ...[
                    const SizedBox(height: Brand.spaceSm),
                    Text(
                      item.text('summary'),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                        height: 1.4,
                      ),
                    ),
                  ],
                ],
              ),
            ),
        ],
      ),
    );
    if (onTap == null) return card;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(Brand.radiusXl),
      child: card,
    );
  }
}

class NewsHalfCard extends StatelessWidget {
  const NewsHalfCard({super.key, required this.item, required this.onTap});
  final Entity item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tone = newsToneFor(item);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(Brand.radiusLg),
      child: Material(
        color: Theme.of(context).colorScheme.surface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(Brand.radiusLg),
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              height: 96,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [tone.$1, tone.$2],
                ),
              ),
              alignment: Alignment.center,
              child: Icon(
                newsIconFor(item),
                size: 36,
                color: Colors.white.withValues(alpha: .95),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(Brand.spaceMd),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.text('publisher'),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: Brand.spaceXs),
                  Text(
                    item.title,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                      height: 1.35,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class NewsCompactCard extends StatelessWidget {
  const NewsCompactCard({super.key, required this.item, required this.onTap});
  final Entity item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tone = newsToneFor(item);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(Brand.radiusLg),
      child: Material(
        color: Theme.of(context).colorScheme.surface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(Brand.radiusLg),
        ),
        child: Padding(
          padding: const EdgeInsets.all(Brand.spaceMd),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.text('publisher'),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.labelMedium?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: Brand.spaceXs),
                    Text(
                      item.title,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                        height: 1.35,
                      ),
                    ),
                    const SizedBox(height: Brand.spaceSm),
                    Text(
                      displayDate(item.text('publishedAt')),
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: Brand.spaceMd),
              Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(Brand.radiusMd),
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [tone.$1, tone.$2],
                  ),
                ),
                alignment: Alignment.center,
                child: Icon(
                  newsIconFor(item),
                  size: 28,
                  color: Colors.white.withValues(alpha: .95),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
