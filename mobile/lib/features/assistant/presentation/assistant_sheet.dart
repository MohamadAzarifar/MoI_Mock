import 'package:flutter/material.dart';
import '../../../core/design_system/theme.dart';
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
    backgroundColor: scheme.surface.withValues(alpha: .97),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(Brand.radiusXl)),
    ),
    builder: (context) {
      final height = MediaQuery.sizeOf(context).height * .9;
      final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
      return Padding(
        padding: EdgeInsets.only(bottom: bottomInset),
        child: SizedBox(
          height: height,
          child: Column(
            children: [
              const SizedBox(height: Brand.spaceMd),
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: scheme.outlineVariant,
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
              ),
              Expanded(
                child: AssistantScreen(
                  intent: intent,
                  contextId: contextId,
                  contextRoute: contextRoute,
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}
