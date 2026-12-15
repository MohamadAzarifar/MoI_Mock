import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import '../features/assistant/presentation/assistant_sheet.dart';

/// Tab roots hosted by [StatefulShellRoute]. Pushing these while a root
/// detail sits above the shell clones the shell page with the same key and
/// trips Navigator's duplicate-page-key assert — always [go] to them instead.
const shellLocations = {'/home', '/wallet', '/services', '/inbox', '/area'};

bool isShellLocation(String location) =>
    shellLocations.contains(Uri.tryParse(location)?.path ?? location);

extension AppNavigation on BuildContext {
  /// Opens [location] with [go] for shell tabs and [push] for detail routes.
  void openRoute(String location) {
    if (isShellLocation(location)) {
      go(location);
    } else {
      push(location);
    }
  }

  Future<void> openAssistant({
    String intent = '',
    String contextId = '',
    String contextRoute = '',
  }) => showAssistantSheet(
    this,
    intent: intent,
    contextId: contextId,
    contextRoute: contextRoute,
  );
}
