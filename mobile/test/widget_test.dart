import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:moi/app/app.dart';
import 'package:moi/app/app_providers.dart';
import 'unit/repository_test.dart' as fixtures;

void main() {
  testWidgets(
    'home renders RTL identity and exactly five navigation destinations',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final repo = (await tester.runAsync(fixtures.createRepository))!;
      await tester.pumpWidget(
        ProviderScope(
          overrides: [repositoryProvider.overrideWith((ref) => repo)],
          child: const CitizenApp(),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('سلام، محمد'), findsOneWidget);
      expect(find.byType(NavigationDestination), findsNWidgets(5));
      expect(
        Directionality.of(tester.element(find.byType(NavigationBar))),
        TextDirection.rtl,
      );
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.runAsync(repo.close);
    },
  );
}
