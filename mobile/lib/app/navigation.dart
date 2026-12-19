import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import '../features/assistant/presentation/assistant_sheet.dart';

/// Tab roots hosted by [StatefulShellRoute]. Pushing these while a root
/// detail sits above the shell clones the shell page with the same key and
/// trips Navigator's duplicate-page-key assert — always [go] to them instead.
const shellLocations = {'/home', '/wallet', '/services', '/inbox', '/area'};

bool isShellLocation(String location) =>
    shellLocations.contains(Uri.tryParse(location)?.path ?? location);

/// Service or case id encoded in a detail path, if any.
String assistantContextIdFromLocation(String location) {
  final path = Uri.tryParse(location)?.path ?? location;
  final parts = path.split('/').where((part) => part.isNotEmpty).toList();
  if (parts.length >= 2 && parts.first == 'services') {
    final id = parts[1];
    if (id.startsWith('SRV-')) return id;
  }
  if (parts.length >= 2 &&
      parts.first == 'inbox' &&
      parts[1].startsWith('CASE-')) {
    return parts[1];
  }
  return '';
}

/// [GoRouterState.of] needs a live page association on the current [ModalRoute].
/// That association can be missing while a route is leaving the stack, so
/// widgets that only need the location should tolerate a null result.
GoRouterState? maybeGoRouterState(BuildContext context) {
  try {
    return GoRouterState.of(context);
  } on GoError {
    final router = GoRouter.maybeOf(context);
    if (router == null) return null;
    try {
      return router.state;
    } on GoError {
      return null;
    } on StateError {
      return null;
    }
  }
}

extension AppNavigation on BuildContext {
  /// Opens [location] with [go] for shell tabs and [push] for detail routes.
  ///
  /// Never [push] a shell tab while a root detail sits above the shell — that
  /// clones the [StatefulShellRoute] page key and asserts in Navigator.
  void openRoute(String location) {
    if (isShellLocation(location)) {
      go(location);
    } else {
      push(location);
    }
  }

  /// Like [push], but routes shell tabs through [go] (see [openRoute]).
  Future<T?> pushRoute<T extends Object?>(String location, {Object? extra}) {
    if (isShellLocation(location)) {
      go(location, extra: extra);
      return Future<T?>.value();
    }
    return push<T>(location, extra: extra);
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
