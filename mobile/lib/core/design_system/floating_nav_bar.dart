import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'theme.dart';

/// Apple-style floating frosted tab dock.
abstract final class FloatingNavMetrics {
  static const barHeight = 66.0;
  static const floatGap = 16.0;
  static const topBreathing = 10.0;
  static const horizontalInset = 8.0;
  static const radius = 999.0;

  /// Height of the floating dock chrome (excluding system home-indicator inset).
  static const contentClearance = topBreathing + barHeight + floatGap;
}

/// Marks shell tab content so scrollables can pad under the floating dock
/// without creating an opaque Scaffold bottom strip.
class FloatingNavInset extends InheritedWidget {
  const FloatingNavInset({
    super.key,
    required this.clearance,
    required super.child,
  });

  final double clearance;

  static double of(BuildContext context) =>
      context
          .dependOnInheritedWidgetOfExactType<FloatingNavInset>()
          ?.clearance ??
      0;

  @override
  bool updateShouldNotify(FloatingNavInset oldWidget) =>
      clearance != oldWidget.clearance;
}

class FloatingPillNavBar extends StatelessWidget {
  const FloatingPillNavBar({
    super.key,
    required this.selectedIndex,
    required this.onDestinationSelected,
    required this.icons,
    required this.labels,
  });

  final int selectedIndex;
  final ValueChanged<int> onDestinationSelected;
  final List<IconData> icons;
  final List<String> labels;

  @override
  Widget build(BuildContext context) {
    assert(icons.length == labels.length);
    final bottom = MediaQuery.viewPaddingOf(context).bottom;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    // Light mode needs enough opacity + rim to stay visible on Brand.page /
    // white cards; pure low-alpha white disappears on pale backgrounds.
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

    return Padding(
      padding: EdgeInsets.fromLTRB(
        FloatingNavMetrics.horizontalInset,
        FloatingNavMetrics.topBreathing,
        FloatingNavMetrics.horizontalInset,
        FloatingNavMetrics.floatGap + bottom,
      ),
      child: Semantics(
        container: true,
        label: 'Navigation',
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(FloatingNavMetrics.radius),
            boxShadow: [
              BoxShadow(
                color: Brand.ink.withValues(alpha: isDark ? 0.50 : 0.18),
                blurRadius: 36,
                spreadRadius: -4,
                offset: const Offset(0, 14),
              ),
              BoxShadow(
                color: Brand.ink.withValues(alpha: isDark ? 0.28 : 0.08),
                blurRadius: 12,
                offset: const Offset(0, 4),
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
            borderRadius: BorderRadius.circular(FloatingNavMetrics.radius),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 50, sigmaY: 50),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(
                    FloatingNavMetrics.radius,
                  ),
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [fillTop, fillBottom],
                  ),
                  border: Border.all(color: outline, width: isDark ? 0.5 : 1),
                ),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(
                      FloatingNavMetrics.radius,
                    ),
                    border: Border(top: BorderSide(color: edge, width: 0.8)),
                  ),
                  child: SizedBox(
                    height: FloatingNavMetrics.barHeight,
                    child: Row(
                      children: [
                        for (var i = 0; i < icons.length; i++)
                          Expanded(
                            child: _NavItem(
                              key: Key('nav-$i'),
                              icon: icons[i],
                              label: labels[i],
                              selected: selectedIndex == i,
                              onTap: () {
                                if (selectedIndex != i) {
                                  HapticFeedback.selectionClick();
                                }
                                onDestinationSelected(i);
                              },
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
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    super.key,
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final active = scheme.primary;
    // Prefer solid secondary ink over low-alpha onSurface — frosted glass
    // washes out translucent greys (WCAG UI contrast ~3:1 / iOS inactive tab).
    final idle = isDark
        ? scheme.onSurface.withValues(alpha: 0.78)
        : Brand.ink.withValues(alpha: 0.72);

    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 7),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 240),
                  curve: Curves.easeOutCubic,
                  width: 52,
                  height: 32,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: selected
                        ? active.withValues(alpha: 0.12)
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: AnimatedScale(
                    scale: selected ? 1.04 : 1,
                    duration: const Duration(milliseconds: 240),
                    curve: Curves.easeOutBack,
                    child: Icon(
                      icon,
                      size: 26,
                      fill: selected ? 1 : 0,
                      weight: selected ? 500 : 400,
                      opticalSize: 28,
                      color: selected ? active : idle,
                    ),
                  ),
                ),
                const SizedBox(height: 2),
                AnimatedDefaultTextStyle(
                  duration: const Duration(milliseconds: 200),
                  curve: Curves.easeOutCubic,
                  style: TextStyle(
                    fontFamily: 'Vazirmatn',
                    color: selected ? active : idle,
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
                    fontSize: 12,
                    height: 1.2,
                    letterSpacing: -0.1,
                  ),
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
