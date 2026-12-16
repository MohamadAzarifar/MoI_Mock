import 'dart:async';

import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../../../app/navigation.dart';
import '../../../core/design_system/components.dart';
import '../../../core/design_system/theme.dart';
import '../../../core/localization/catalog.dart';
import '../../../domain/entities/entity.dart';

const _sparkle = Brand.sky;

/// Off-palette carousel tones (not Brand / Coolors), cycled per slide.
const _carouselTones = <(Color, Color)>[
  (Color(0xFF5B21B6), Color(0xFF2E1065)), // violet
  (Color(0xFF9F1239), Color(0xFF4C0519)), // rose
  (Color(0xFF166534), Color(0xFF14532D)), // forest
  (Color(0xFF1D4ED8), Color(0xFF1E3A8A)), // royal
  (Color(0xFF86198F), Color(0xFF701A75)), // fuchsia
  (Color(0xFF9A3412), Color(0xFF7C2D12)), // rust
];

(Color, Color) _toneFor(int index) =>
    _carouselTones[index % _carouselTones.length];

IconData _bannerIcon(String destination) {
  if (destination == 'assistant') return Symbols.auto_awesome_rounded;
  if (destination.contains('religiousMinorities')) {
    return Symbols.church_rounded;
  }
  if (destination.contains('ngo')) return Symbols.groups_rounded;
  return Symbols.campaign_rounded;
}

List<String> _bannerDetails(Entity banner) => banner
    .items('details')
    .map((e) => e.toString())
    .where((e) => e.isNotEmpty)
    .toList();

/// Swipeable branded promo cards for the home dashboard.
class HomeBannerCarousel extends StatefulWidget with EdgeToEdgeWidget {
  const HomeBannerCarousel({super.key, required this.banners});
  final List<Entity> banners;

  @override
  State<HomeBannerCarousel> createState() => _HomeBannerCarouselState();
}

class _HomeBannerCarouselState extends State<HomeBannerCarousel> {
  late final PageController _controller;
  int _index = 0;
  int _detailIndex = 0;
  Timer? _detailTimer;
  Timer? _pageTimer;
  bool? _lastReduceMotion;

  @override
  void initState() {
    super.initState();
    _controller = PageController(viewportFraction: 0.86);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final reduce = MediaQuery.disableAnimationsOf(context);
    if (_lastReduceMotion != reduce) {
      _lastReduceMotion = reduce;
      _syncDetailTimer();
      _syncPageTimer();
    }
  }

  @override
  void didUpdateWidget(covariant HomeBannerCarousel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(oldWidget.banners, widget.banners)) {
      _detailIndex = 0;
      _syncDetailTimer();
      _syncPageTimer();
    }
  }

  @override
  void dispose() {
    _detailTimer?.cancel();
    _pageTimer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  bool get _reduceMotion =>
      _lastReduceMotion ?? MediaQuery.disableAnimationsOf(context);

  void _syncDetailTimer() {
    _detailTimer?.cancel();
    _detailTimer = null;
    if (_reduceMotion || widget.banners.isEmpty) return;
    final details = _bannerDetails(widget.banners[_index]);
    if (details.length < 2) return;
    _detailTimer = Timer.periodic(const Duration(milliseconds: 2800), (_) {
      if (!mounted) return;
      final current = _bannerDetails(widget.banners[_index]);
      if (current.length < 2) return;
      setState(() => _detailIndex = (_detailIndex + 1) % current.length);
    });
  }

  void _syncPageTimer() {
    _pageTimer?.cancel();
    _pageTimer = null;
    if (_reduceMotion || widget.banners.length < 2) return;
    _pageTimer = Timer.periodic(const Duration(seconds: 7), (_) {
      if (!mounted || !_controller.hasClients) return;
      final next = (_index + 1) % widget.banners.length;
      _controller.animateToPage(
        next,
        duration: const Duration(milliseconds: 420),
        curve: Curves.easeOutCubic,
      );
    });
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

    final (activeColor, _) = _toneFor(_index);
    final activeDetails = _bannerDetails(banners[_index]);

    return Column(
      children: [
        SizedBox(
          height: 176,
          child: PageView.builder(
            controller: _controller,
            itemCount: banners.length,
            onPageChanged: (i) {
              setState(() {
                _index = i;
                _detailIndex = 0;
              });
              _syncDetailTimer();
              _syncPageTimer();
            },
            itemBuilder: (context, i) {
              final banner = banners[i];
              final (color, end) = _toneFor(i);
              final active = i == _index;
              final scale = _reduceMotion ? 1.0 : (active ? 1.0 : 0.94);
              final opacity = active ? 1.0 : 0.72;

              return AnimatedScale(
                scale: scale,
                duration: const Duration(milliseconds: 220),
                curve: Curves.easeOutCubic,
                child: AnimatedOpacity(
                  opacity: opacity,
                  duration: const Duration(milliseconds: 220),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: Brand.spaceSm,
                    ),
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(Brand.radiusLg),
                        boxShadow: [
                          BoxShadow(
                            color: color.withValues(alpha: active ? .28 : .12),
                            blurRadius: active ? 18 : 10,
                            offset: const Offset(0, 8),
                          ),
                        ],
                      ),
                      child: Material(
                        color: Colors.transparent,
                        borderRadius: BorderRadius.circular(Brand.radiusLg),
                        clipBehavior: Clip.antiAlias,
                        child: InkWell(
                          onTap: () => _open(banner),
                          child: Semantics(
                            button: true,
                            label: banner.title,
                            child: Ink(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(
                                Brand.radiusLg,
                              ),
                              gradient: LinearGradient(
                                begin: AlignmentDirectional.centerStart,
                                end: AlignmentDirectional.centerEnd,
                                colors: [color, end],
                              ),
                            ),
                            child: Stack(
                              children: [
                                Positioned(
                                  left: -8,
                                  bottom: -12,
                                  child: IgnorePointer(
                                    child: Icon(
                                      _bannerIcon(banner.text('destination')),
                                      size: 96,
                                      color: Colors.white.withValues(
                                        alpha: .14,
                                      ),
                                    ),
                                  ),
                                ),
                                Padding(
                                  padding: const EdgeInsets.all(Brand.spaceLg),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.stretch,
                                    children: [
                                      Row(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  banner.title,
                                                  maxLines: 2,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  style: const TextStyle(
                                                    color: Colors.white,
                                                    fontWeight: FontWeight.bold,
                                                    fontSize: 16,
                                                    height: 1.35,
                                                  ),
                                                ),
                                                const SizedBox(height: 4),
                                                Text(
                                                  banner.text('subtitle'),
                                                  maxLines: 2,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  style: TextStyle(
                                                    color: Colors.white
                                                        .withValues(alpha: .9),
                                                    fontSize: 13,
                                                    height: 1.4,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                          const SizedBox(width: Brand.spaceSm),
                                          Container(
                                            padding:
                                                const EdgeInsetsDirectional.fromSTEB(
                                                  10,
                                                  6,
                                                  8,
                                                  6,
                                                ),
                                            decoration: BoxDecoration(
                                              color: Colors.white.withValues(
                                                alpha: .16,
                                              ),
                                              borderRadius:
                                                  BorderRadius.circular(999),
                                            ),
                                            child: Row(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                Text(
                                                  L.message579,
                                                  style: TextStyle(
                                                    color: Colors.white
                                                        .withValues(alpha: .95),
                                                    fontSize: 12,
                                                    fontWeight: FontWeight.w600,
                                                  ),
                                                ),
                                                Directionality(
                                                  textDirection:
                                                      TextDirection.ltr,
                                                  child: Icon(
                                                    Symbols
                                                        .chevron_left_rounded,
                                                    size: 16,
                                                    color: Colors.white
                                                        .withValues(alpha: .9),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                                      const Spacer(),
                                      if (active && activeDetails.isNotEmpty)
                                        _DetailChip(
                                          text:
                                              activeDetails[_detailIndex %
                                                  activeDetails.length],
                                          animate: !_reduceMotion,
                                        ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          ),
                        ),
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
                        ? activeColor
                        : activeColor.withValues(alpha: .28),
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

class _DetailChip extends StatelessWidget {
  const _DetailChip({required this.text, required this.animate});
  final String text;
  final bool animate;

  @override
  Widget build(BuildContext context) {
    final chip = Container(
      key: ValueKey(text),
      padding: const EdgeInsets.symmetric(
        horizontal: Brand.spaceMd,
        vertical: Brand.spaceXs + 2,
      ),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: .14),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: Colors.white.withValues(alpha: .18)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Symbols.bolt_rounded, size: 14, color: _sparkle),
          const SizedBox(width: Brand.spaceXs),
          Flexible(
            child: Text(
              text,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: Colors.white.withValues(alpha: .95),
                fontSize: 12,
                fontWeight: FontWeight.w600,
                height: 1.2,
              ),
            ),
          ),
        ],
      ),
    );

    if (!animate)
      return Align(alignment: AlignmentDirectional.centerStart, child: chip);

    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 320),
        switchInCurve: Curves.easeOutCubic,
        switchOutCurve: Curves.easeInCubic,
        transitionBuilder: (child, animation) {
          final offset = Tween<Offset>(
            begin: const Offset(0, 0.35),
            end: Offset.zero,
          ).animate(animation);
          return FadeTransition(
            opacity: animation,
            child: SlideTransition(position: offset, child: child),
          );
        },
        child: chip,
      ),
    );
  }
}
