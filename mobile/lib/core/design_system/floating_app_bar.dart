import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../localization/catalog.dart';
import '../localization/formatters.dart';
import 'floating_nav_bar.dart';
import 'theme.dart';

abstract final class FloatingChromeMetrics {
  static const barHeight = 52.0;
  static const topGap = 8.0;
  static const horizontalInset = 12.0;
  static const gap = 8.0;
  static const radius = 999.0;
  static const circleSize = 52.0;
  static const iconSlot = 48.0;

  /// Height of floating top chrome excluding status-bar inset.
  static const contentClearance = topGap + barHeight;
}

/// Marks content so scrollables can pad under the floating app bar.
class FloatingAppBarInset extends InheritedWidget {
  const FloatingAppBarInset({
    super.key,
    required this.clearance,
    required super.child,
  });

  final double clearance;

  static double of(BuildContext context) =>
      context
          .dependOnInheritedWidgetOfExactType<FloatingAppBarInset>()
          ?.clearance ??
      0;

  @override
  bool updateShouldNotify(FloatingAppBarInset oldWidget) =>
      clearance != oldWidget.clearance;
}

enum FloatingEdge { top, bottom }

/// Full-width edge scrim clipped to chrome height; soft blur ramp into content.
class FloatingEdgeScrim extends StatelessWidget {
  const FloatingEdgeScrim({
    super.key,
    required this.edge,
    required this.height,
  });

  /// `top` fades downward into content; `bottom` fades upward.
  final FloatingEdge edge;
  final double height;

  static const _steps = 4;
  static const _minSigma = 0.0;
  static const _maxSigma = 0.7;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final base = isDark ? const Color(0xFF101D2B) : Brand.page;
    final isTop = edge == FloatingEdge.top;
    final begin = isTop ? Alignment.topCenter : Alignment.bottomCenter;
    final end = isTop ? Alignment.bottomCenter : Alignment.topCenter;
    final strip = height / _steps;

    return IgnorePointer(
      child: SizedBox(
        height: height,
        width: double.infinity,
        child: ClipRect(
          child: Stack(
            fit: StackFit.expand,
            children: [
              // i=0 at outer/chrome edge (more blur) → content edge (softer).
              for (var i = 0; i < _steps; i++)
                Positioned(
                  left: 0,
                  right: 0,
                  top: isTop ? strip * i : null,
                  bottom: isTop ? null : strip * i,
                  height: strip + 1,
                  child: BackdropFilter(
                    filter: ImageFilter.blur(
                      sigmaX:
                          _maxSigma -
                          (_maxSigma - _minSigma) * (i / (_steps - 1)),
                      sigmaY:
                          _maxSigma -
                          (_maxSigma - _minSigma) * (i / (_steps - 1)),
                    ),
                    child: const ColoredBox(color: Color(0x00000000)),
                  ),
                ),
              DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: begin,
                    end: end,
                    colors: [
                      base.withValues(alpha: isDark ? 0.40 : 0.42),
                      base.withValues(alpha: isDark ? 0.14 : 0.16),
                      base.withValues(alpha: 0),
                    ],
                    stops: const [0, 0.6, 1],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class FloatingGlassSurface extends StatelessWidget {
  const FloatingGlassSurface({
    super.key,
    required this.child,
    this.borderRadius,
    this.height,
    this.width,
  });

  final Widget child;
  final BorderRadius? borderRadius;
  final double? height;
  final double? width;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final radius =
        borderRadius ?? BorderRadius.circular(FloatingChromeMetrics.radius);
    final fillTop = isDark
        ? Colors.white.withValues(alpha: 0.14)
        : const Color(0xF2FFFFFF);
    final fillBottom = isDark
        ? Colors.white.withValues(alpha: 0.08)
        : const Color(0xEBF4F6FA);
    final edge = isDark
        ? Colors.white.withValues(alpha: 0.16)
        : Colors.white.withValues(alpha: 0.95);
    final outline = isDark
        ? Colors.white.withValues(alpha: 0.10)
        : Brand.ink.withValues(alpha: 0.14);

    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: [
          BoxShadow(
            color: Brand.ink.withValues(alpha: isDark ? 0.50 : 0.18),
            blurRadius: 28,
            spreadRadius: -4,
            offset: const Offset(0, 10),
          ),
          BoxShadow(
            color: Brand.ink.withValues(alpha: isDark ? 0.28 : 0.08),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
          if (!isDark)
            BoxShadow(
              color: Brand.ink.withValues(alpha: 0.04),
              blurRadius: 2,
              offset: const Offset(0, 1),
            ),
        ],
      ),
      child: ClipRRect(
        borderRadius: radius,
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 40, sigmaY: 40),
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: radius,
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [fillTop, fillBottom],
              ),
              border: Border.all(color: outline, width: isDark ? 0.5 : 1),
            ),
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: radius,
                border: Border(top: BorderSide(color: edge, width: 0.8)),
              ),
              child: SizedBox(height: height, width: width, child: child),
            ),
          ),
        ),
      ),
    );
  }
}

class FloatingGlassPill extends StatelessWidget {
  const FloatingGlassPill({super.key, required this.child, this.height});

  final Widget child;
  final double? height;

  @override
  Widget build(BuildContext context) => FloatingGlassSurface(
    height: height ?? FloatingChromeMetrics.barHeight,
    child: child,
  );
}

class FloatingCircleButton extends StatelessWidget {
  const FloatingCircleButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.primary;
    return Tooltip(
      message: tooltip,
      child: FloatingGlassSurface(
        width: FloatingChromeMetrics.circleSize,
        height: FloatingChromeMetrics.circleSize,
        borderRadius: BorderRadius.circular(
          FloatingChromeMetrics.circleSize / 2,
        ),
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          child: Center(child: Icon(icon, size: 24, color: color, weight: 400)),
        ),
      ),
    );
  }
}

class _ChromeIconButton extends StatelessWidget {
  const _ChromeIconButton({
    required this.icon,
    required this.tooltip,
    required this.onTap,
    this.badgeCount = 0,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;
  final int badgeCount;

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.primary;
    final iconWidget = Icon(icon, size: 22, color: color, weight: 400);
    return Tooltip(
      message: tooltip,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: SizedBox(
          width: FloatingChromeMetrics.iconSlot,
          height: FloatingChromeMetrics.barHeight,
          child: Center(
            child: badgeCount > 0
                ? Badge(
                    isLabelVisible: true,
                    label: Text(fa(badgeCount)),
                    child: iconWidget,
                  )
                : iconWidget,
          ),
        ),
      ),
    );
  }
}

/// Shell top chrome: profile circle + actions pill.
class FloatingShellAppBar extends StatelessWidget {
  const FloatingShellAppBar({
    super.key,
    required this.onProfile,
    required this.onSearch,
    required this.onNotifications,
    required this.onAssistant,
    this.notificationCount = 0,
  });

  final VoidCallback onProfile;
  final VoidCallback onSearch;
  final VoidCallback onNotifications;
  final VoidCallback onAssistant;
  final int notificationCount;

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.viewPaddingOf(context).top;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        FloatingChromeMetrics.horizontalInset,
        top + FloatingChromeMetrics.topGap,
        FloatingChromeMetrics.horizontalInset,
        0,
      ),
      child: SizedBox(
        height: FloatingChromeMetrics.circleSize,
        child: Row(
          children: [
            FloatingCircleButton(
              icon: Symbols.person_rounded,
              tooltip: L.message042,
              onTap: onProfile,
            ),
            const Spacer(),
            FloatingGlassPill(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _ChromeIconButton(
                    icon: Symbols.search_rounded,
                    tooltip: L.message171,
                    onTap: onSearch,
                  ),
                  _ChromeIconButton(
                    icon: Symbols.notifications_rounded,
                    tooltip: L.message043,
                    onTap: onNotifications,
                    badgeCount: notificationCount,
                  ),
                  _ChromeIconButton(
                    icon: Symbols.chat_rounded,
                    tooltip: L.message041,
                    onTap: onAssistant,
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

/// Detail top chrome: back circle + title pill + home circle.
class FloatingDetailAppBar extends StatelessWidget {
  const FloatingDetailAppBar({
    super.key,
    required this.title,
    required this.onBack,
    required this.onHome,
  });

  final String title;
  final VoidCallback onBack;
  final VoidCallback onHome;

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.viewPaddingOf(context).top;
    final primary = Theme.of(context).colorScheme.primary;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        FloatingChromeMetrics.horizontalInset,
        top + FloatingChromeMetrics.topGap,
        FloatingChromeMetrics.horizontalInset,
        0,
      ),
      child: SizedBox(
        height: FloatingChromeMetrics.circleSize,
        child: Row(
          children: [
            FloatingCircleButton(
              icon: Symbols.arrow_back_rounded,
              tooltip: L.message004,
              onTap: onBack,
            ),
            const SizedBox(width: FloatingChromeMetrics.gap),
            Expanded(
              child: FloatingGlassPill(
                height: FloatingChromeMetrics.circleSize,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontFamily: 'Vazirmatn',
                        color: primary,
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        height: 1.2,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: FloatingChromeMetrics.gap),
            FloatingCircleButton(
              icon: Symbols.home_rounded,
              tooltip: L.message005,
              onTap: onHome,
            ),
          ],
        ),
      ),
    );
  }
}

/// Scrim heights match floating chrome exactly (no overflow into content).
abstract final class FloatingEdgeScrimMetrics {
  static double topHeight(BuildContext context) =>
      MediaQuery.viewPaddingOf(context).top +
      FloatingChromeMetrics.topGap +
      FloatingChromeMetrics.circleSize;

  static double bottomHeight(BuildContext context) =>
      MediaQuery.viewPaddingOf(context).bottom +
      FloatingNavMetrics.floatGap +
      FloatingNavMetrics.barHeight +
      FloatingNavMetrics.topBreathing;
}
