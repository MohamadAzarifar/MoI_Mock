import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import '../../../core/design_system/floating_app_bar.dart';
import '../../../core/design_system/theme.dart';
import '../../../core/localization/catalog.dart';
import 'assistant_screen.dart';

Future<void> showAssistantSheet(
  BuildContext context, {
  String intent = '',
  String contextId = '',
  String contextRoute = '',
}) {
  final scheme = Theme.of(context).colorScheme;
  return showModalBottomSheet<void>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    enableDrag: true,
    isDismissible: true,
    backgroundColor: scheme.surface.withValues(alpha: .97),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(Brand.radiusXl)),
    ),
    builder: (context) => _AssistantSheetBody(
      intent: intent,
      contextId: contextId,
      contextRoute: contextRoute,
    ),
  );
}

class _AssistantSheetBody extends StatefulWidget {
  const _AssistantSheetBody({
    required this.intent,
    required this.contextId,
    required this.contextRoute,
  });

  final String intent, contextId, contextRoute;

  @override
  State<_AssistantSheetBody> createState() => _AssistantSheetBodyState();
}

class _AssistantSheetBodyState extends State<_AssistantSheetBody> {
  final actions = AssistantHeaderActions();

  static const _headerClearance =
      Brand.spaceMd + FloatingChromeMetrics.circleSize + Brand.spaceSm;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    return Padding(
      padding: EdgeInsets.only(bottom: bottomInset),
      child: DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.92,
        minChildSize: 0.4,
        maxChildSize: 0.92,
        shouldCloseOnMinExtent: true,
        builder: (context, scrollController) {
          return ClipRRect(
            borderRadius: const BorderRadius.vertical(
              top: Radius.circular(Brand.radiusXl),
            ),
            child: Stack(
              fit: StackFit.expand,
              children: [
                FloatingAppBarInset(
                  clearance: _headerClearance,
                  child: AssistantScreen(
                    intent: widget.intent,
                    contextId: widget.contextId,
                    contextRoute: widget.contextRoute,
                    scrollController: scrollController,
                    showHeaderActions: false,
                    headerActions: actions,
                  ),
                ),
                Positioned(
                  left: 0,
                  right: 0,
                  top: 0,
                  child: FloatingEdgeScrim(
                    edge: FloatingEdge.top,
                    height: _headerClearance,
                    color: scheme.surface,
                  ),
                ),
                Positioned(
                  left: 0,
                  right: 0,
                  top: 0,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(
                      FloatingChromeMetrics.horizontalInset,
                      Brand.spaceMd,
                      FloatingChromeMetrics.horizontalInset,
                      Brand.spaceSm,
                    ),
                    child: SizedBox(
                      height: FloatingChromeMetrics.circleSize,
                      child: Row(
                        children: [
                          FloatingCircleButton(
                            icon: Symbols.close_rounded,
                            tooltip: L.message333,
                            onTap: () => Navigator.pop(context),
                          ),
                          Expanded(
                            child: Center(
                              child: Container(
                                width: 40,
                                height: 4,
                                decoration: BoxDecoration(
                                  color: scheme.outlineVariant,
                                  borderRadius: BorderRadius.circular(999),
                                ),
                              ),
                            ),
                          ),
                          FloatingGlassPill(
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                FloatingChromeIconButton(
                                  icon: Symbols.history_rounded,
                                  tooltip: L.message132,
                                  onTap: () => actions.showHistory?.call(),
                                ),
                                FloatingChromeIconButton(
                                  icon: Symbols.add_comment_rounded,
                                  tooltip: L.message134,
                                  onTap: () => actions.newChat?.call(),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
