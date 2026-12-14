import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../../../app/navigation.dart';
import '../../../core/design_system/theme.dart';
import '../../../domain/entities/entity.dart';

Color _bannerColor(String key) => switch (key) {
  'teal' => Brand.teal,
  'ink' => Brand.ink,
  _ => Brand.primary,
};

IconData _bannerIcon(String destination) {
  if (destination == 'assistant') return Symbols.auto_awesome_rounded;
  if (destination.contains('religiousMinorities')) {
    return Symbols.church_rounded;
  }
  if (destination.contains('ngo')) return Symbols.groups_rounded;
  return Symbols.campaign_rounded;
}

/// Swipeable branded promo cards for the home dashboard.
class HomeBannerCarousel extends StatefulWidget {
  const HomeBannerCarousel({super.key, required this.banners});
  final List<Entity> banners;

  @override
  State<HomeBannerCarousel> createState() => _HomeBannerCarouselState();
}

class _HomeBannerCarouselState extends State<HomeBannerCarousel> {
  late final PageController _controller;
  int _index = 0;

  @override
  void initState() {
    super.initState();
    _controller = PageController();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _open(Entity banner) {
    final destination = banner.text('destination');
    if (destination == 'assistant') {
      context.openAssistant();
    } else if (destination.isNotEmpty) {
      context.openRoute(destination);
    }
  }

  @override
  Widget build(BuildContext context) {
    final banners = widget.banners;
    if (banners.isEmpty) return const SizedBox.shrink();

    return Column(
      children: [
        SizedBox(
          height: 148,
          child: PageView.builder(
            controller: _controller,
            itemCount: banners.length,
            onPageChanged: (i) => setState(() => _index = i),
            itemBuilder: (context, i) {
              final banner = banners[i];
              final color = _bannerColor(banner.text('color'));
              return Padding(
                padding: EdgeInsetsDirectional.only(
                  end: i < banners.length - 1 ? Brand.spaceMd : 0,
                ),
                child: Material(
                  color: color,
                  borderRadius: BorderRadius.circular(Brand.radiusLg),
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: () => _open(banner),
                    child: Padding(
                      padding: const EdgeInsets.all(Brand.spaceLg),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(
                            _bannerIcon(banner.text('destination')),
                            color: const Color(0xFF8EE5DA),
                            size: 28,
                          ),
                          const SizedBox(width: Brand.spaceMd),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  banner.title,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                    height: 1.4,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  banner.text('subtitle'),
                                  maxLines: 3,
                                  overflow: TextOverflow.ellipsis,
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
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        if (banners.length > 1) ...[
          const SizedBox(height: Brand.spaceMd),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (var i = 0; i < banners.length; i++)
                AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  margin: const EdgeInsets.symmetric(horizontal: 3),
                  width: i == _index ? 16 : 6,
                  height: 6,
                  decoration: BoxDecoration(
                    color: i == _index
                        ? Brand.primary
                        : Brand.primary.withValues(alpha: .28),
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
            ],
          ),
        ],
      ],
    );
  }
}
