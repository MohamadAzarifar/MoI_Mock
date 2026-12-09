import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:moi/app/navigation.dart';
import '../helpers.dart';

void main() {
  testWidgets('go to shell over detail does not duplicate keys', (tester) async {
    final repo = await mountApp(tester, route: '/home');
    final context = tester.element(find.byType(Scaffold).first);
    final router = GoRouter.of(context);

    router.push('/notifications');
    await settle(tester);
    expect(tester.takeException(), isNull, reason: 'after push notifications');

    // Shell tabs must use go while a root detail sits above the shell.
    router.go('/assistant');
    await settle(tester);
    expect(tester.takeException(), isNull, reason: 'after go assistant');

    await unmountApp(tester, repo);
  });

  testWidgets('openRoute sends shell tabs via go', (tester) async {
    final repo = await mountApp(tester, route: '/home');
    final context = tester.element(find.byType(Scaffold).first);

    GoRouter.of(context).push('/profile');
    await settle(tester);
    expect(tester.takeException(), isNull);

    tester.element(find.byType(Scaffold).first).openRoute('/services');
    await settle(tester);
    expect(tester.takeException(), isNull, reason: 'openRoute to /services');

    await unmountApp(tester, repo);
  });

  testWidgets('push same pattern twice uses unique page keys', (tester) async {
    final repo = await mountApp(tester, route: '/home');
    final context = tester.element(find.byType(Scaffold).first);
    final router = GoRouter.of(context);

    router.push('/services/SRV-001');
    await settle(tester);
    expect(tester.takeException(), isNull);

    router.push('/services/SRV-002');
    await settle(tester);
    expect(
      tester.takeException(),
      isNull,
      reason: 'after pushing two /services/:id',
    );

    await unmountApp(tester, repo);
  });
}
